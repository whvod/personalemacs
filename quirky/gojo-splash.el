;;; gojo-splash.el --- Hollow Purple cutscene while a frame is laid out -*- lexical-binding: t; -*-

;; Package-Requires: ((emacs "29.1"))

;;; Commentary:

;; A full-frame, ~5 second pixel-art cutscene: the cursed-gotchi pet in its
;; Gojo form lifts the blindfold, gathers Blue and Red, merges them into
;; Hollow Purple and fires it across the screen.  The purple floods the
;; screen, fades to black, and the frame underneath shows.
;;
;; It plays in a child frame laid over the frame, so whatever is built
;; underneath (the startup layout in home/.spacemacs) stays out of sight
;; until the blast clears.
;;
;; Started with HOLD, it waits on its opening shot (Gojo under the stars,
;; "Opening your workspace…") until `gojo-splash-release': the frame can be
;; covered the moment it appears, however long the work underneath takes,
;; and the attack plays once that work is done.
;;
;;   (gojo-splash-start FRAME ON-DONE HOLD)  cover FRAME; call ON-DONE at the end
;;   (gojo-splash-release FRAME)             a held cutscene plays on
;;   M-x gojo-splash                         watch it over the current frame
;;
;; Pixels are two spaces with a background colour, as in the pet window,
;; drawn in a smaller font so the art is finer.  Each frame is computed
;; from the time since the start, so a busy Emacs drops frames but the
;; cutscene still ends on time.

;;; Code:

(require 'cl-lib)
(require 'face-remap)
(require 'cursed-gotchi)

;;;; Settings

(defgroup gojo-splash nil
  "Hollow Purple cutscene shown while a frame is laid out."
  :group 'cursed-gotchi)

(defcustom gojo-splash-duration 5.0
  "Length of the cutscene, in seconds."
  :type 'number)

(defcustom gojo-splash-fps 15
  "Frames per second to aim for (a busy Emacs drops some)."
  :type 'integer)

(defcustom gojo-splash-hold-at 0.85
  "Story time (0 to 5) a held cutscene waits at: just before the blindfold
comes up.  Until then the story is a still (only the stars move), so a
held cutscene starts right there."
  :type 'number)

(defcustom gojo-splash-hold-max 20
  "Seconds a held cutscene waits at most before playing on by itself."
  :type 'number)

(defcustom gojo-splash-load-fps 10
  "Frames per second while Emacs is busy loading files (during startup, say),
when timers can't run.  During startup a held cutscene only turns its
spinner, which costs little; a playing one is drawn whole, which costs
that loading some time."
  :type 'integer)

(defcustom gojo-splash-pixel-size 12
  "Width of one art pixel on screen, in screen pixels.
Smaller is finer and costs more per frame."
  :type 'integer)

;;;; Colours (integers #xRRGGBB)

(defconst gojo-splash--bg #x07040f "Night sky, bottom; also the frame background.")
(defconst gojo-splash--sky-top #x1a0c38 "Night sky, top.")
(defconst gojo-splash--blue #x38bdf8)
(defconst gojo-splash--blue-core #xe0f2fe)
(defconst gojo-splash--red #xf43f5e)
(defconst gojo-splash--red-core #xffe4e6)
(defconst gojo-splash--purple #xa855f7)
(defconst gojo-splash--purple-core #xfdf4ff)
(defconst gojo-splash--deep #x4c1d95 "The purple the flood settles into.")
(defconst gojo-splash--aura #x7dd3fc)
(defconst gojo-splash--claude #xd97757 "Claude's spinner orange.")

(defsubst gojo-splash--r (c) (ash c -16))
(defsubst gojo-splash--g (c) (logand (ash c -8) 255))
(defsubst gojo-splash--b (c) (logand c 255))

(defun gojo-splash--mix (c1 c2 a)
  "C1 moved toward C2 by A (0 to 1)."
  (cond ((<= a 0) c1)
        ((>= a 1) c2)
        (t (let ((b (- 1.0 a)))
             (+ (ash (round (+ (* b (gojo-splash--r c1)) (* a (gojo-splash--r c2)))) 16)
                (ash (round (+ (* b (gojo-splash--g c1)) (* a (gojo-splash--g c2)))) 8)
                (round (+ (* b (gojo-splash--b c1)) (* a (gojo-splash--b c2)))))))))

(defun gojo-splash--add (c1 c2 a)
  "C1 plus A times C2: light adding up, each channel capped at 255."
  (if (<= a 0) c1
    (+ (ash (min 255 (round (+ (gojo-splash--r c1) (* a (gojo-splash--r c2))))) 16)
       (ash (min 255 (round (+ (gojo-splash--g c1) (* a (gojo-splash--g c2))))) 8)
       (min 255 (round (+ (gojo-splash--b c1) (* a (gojo-splash--b c2))))))))

(defun gojo-splash--hex (c)
  "C as a \"#rrggbb\" string."
  (format "#%06x" c))

(defvar gojo-splash--palette nil
  "The pet's palette as (CODE . INTEGER), built on first use.")

(defun gojo-splash--palette ()
  (or gojo-splash--palette
      (setq gojo-splash--palette
            (mapcar (lambda (p) (cons (car p) (string-to-number (substring (cdr p) 1) 16)))
                    cursed-gotchi--palette))))

;;;; Canvas: a grid of colours, W wide and H tall

(cl-defstruct (gojo-splash--canvas
               (:constructor gojo-splash--canvas-create
                             (w h aspect &aux (cells (make-vector (* w h) gojo-splash--bg))))
               (:copier nil))
  "W x H pixels.  ASPECT is a pixel's height over its width on screen."
  w h aspect cells)

(defsubst gojo-splash--at (cv x y)
  (aref (gojo-splash--canvas-cells cv) (+ x (* y (gojo-splash--canvas-w cv)))))

(defun gojo-splash--put (cv x y c)
  "Set pixel X, Y of CV to C, if it is on the canvas."
  (let ((w (gojo-splash--canvas-w cv)))
    (when (and (>= x 0) (>= y 0) (< x w) (< y (gojo-splash--canvas-h cv)))
      (aset (gojo-splash--canvas-cells cv) (+ x (* y w)) c))))

(defun gojo-splash--light (cv x y c a)
  "Add C at strength A to pixel X, Y of CV."
  (let ((w (gojo-splash--canvas-w cv)))
    (when (and (>= x 0) (>= y 0) (< x w) (< y (gojo-splash--canvas-h cv)))
      (let ((i (+ x (* y w))) (cells (gojo-splash--canvas-cells cv)))
        (aset cells i (gojo-splash--add (aref cells i) c a))))))

(defun gojo-splash--each (cv x0 y0 x1 y1 fn)
  "For each pixel in X0..X1, Y0..Y1 (clipped to CV), set it to (FN X Y OLD)."
  (let* ((w (gojo-splash--canvas-w cv))
         (cells (gojo-splash--canvas-cells cv))
         (xa (max 0 x0)) (xb (min (1- w) x1))
         (ya (max 0 y0)) (yb (min (1- (gojo-splash--canvas-h cv)) y1)))
    (cl-loop for y from ya to yb do
             (cl-loop for x from xa to xb
                      for i = (+ x (* y w))
                      do (aset cells i (funcall fn x y (aref cells i)))))))

(defun gojo-splash--wash (cv c a)
  "Move every pixel of CV toward C by A (a flash, or a fade)."
  (when (> a 0)
    (let ((cells (gojo-splash--canvas-cells cv)))
      (dotimes (i (length cells))
        (aset cells i (gojo-splash--mix (aref cells i) c a))))))

(defun gojo-splash--flash (cv c a)
  "Light all of CV with C at strength A: brighter, not greyer."
  (when (> a 0)
    (let ((cells (gojo-splash--canvas-cells cv)))
      (dotimes (i (length cells))
        (aset cells i (gojo-splash--add (aref cells i) c a))))))

;;;; Shapes

(defun gojo-splash--orb (cv cx cy r color core &optional halo strength)
  "A glowing ball centred on CX, CY with radius R (in pixel widths).
CORE at the centre, COLOR at the rim, then a glow reaching HALO radii
further out (default 1.4) at STRENGTH (default 0.85)."
  (when (> r 0.05)
    (let* ((halo (or halo 1.4))
           (strength (or strength 0.85))
           (asp (gojo-splash--canvas-aspect cv))
           (reach (* r (+ 1 halo))))
      (gojo-splash--each
       cv (floor (- cx reach)) (floor (- cy (/ reach asp)))
       (ceiling (+ cx reach)) (ceiling (+ cy (/ reach asp)))
       (lambda (x y old)
         (let* ((dx (- (+ x 0.5) cx))
                (dy (* asp (- (+ y 0.5) cy)))
                (d (/ (sqrt (+ (* dx dx) (* dy dy))) r)))
           (cond ((<= d 1) (gojo-splash--mix color core (expt (- 1 d) 0.8)))
                 ((< d (+ 1 halo))
                  (gojo-splash--add old color
                                    (* strength (expt (- 1 (/ (- d 1) halo)) 2))))
                 (t old))))))))

(defun gojo-splash--sprite (cv rows x0 y0 scale)
  "Draw pixel-art ROWS (pet palette codes) at X0, Y0, each art pixel SCALE wide."
  (let ((pal (gojo-splash--palette)))
    (cl-loop for row in rows for sy from 0 do
             (cl-loop for code across row for sx from 0
                      for c = (cdr (assq code pal))
                      when c do
                      (dotimes (i scale)
                        (dotimes (j scale)
                          (gojo-splash--put cv (+ x0 (* sx scale) i)
                                            (+ y0 (* sy scale) j) c)))))))

(defun gojo-splash--pointing (rows)
  "ROWS of a Gojo sprite with the right arm stretched out to the right.
The sprite gets 6 pixels wider (24 in all); the hand ends at column 23."
  (cl-loop for row in rows for i from 0
           collect (cond ((memq i '(15 16)) (concat (substring row 0 17) "NNNNNSS"))
                         ;; That hand no longer hangs at the hip.
                         ((= i 17) (concat (substring row 0 15) "........."))
                         (t (concat row "......")))))

(defun gojo-splash--beam (cv xs xe cy hs he tt)
  "The blast: a band from XS to XE on row CY, half-height HS growing to HE
\(in pixel widths), with a white-hot middle.  TT makes the edges ripple."
  (let* ((asp (gojo-splash--canvas-aspect cv))
         (span (max 1.0 (- xe xs)))
         (hmax (* 1.4 (max hs he))))
    (gojo-splash--each
     cv (floor xs) (floor (- cy (/ hmax asp))) (ceiling xe) (ceiling (+ cy (/ hmax asp)))
     (lambda (x y old)
       (let* ((f (/ (- x xs) span))
              (hh (* (+ hs (* (- he hs) f))
                     (+ 1 (* 0.08 (sin (+ (* x 0.7) (* tt 40)))))))
              (d (/ (abs (* asp (- (+ y 0.5) cy))) (max hh 0.5))))
         (cond ((< d 1) (gojo-splash--mix gojo-splash--purple gojo-splash--purple-core
                                          (expt (- 1 d) 1.2)))
               ((< d 1.4) (gojo-splash--add old gojo-splash--purple
                                            (* 0.9 (expt (- 1 (/ (- d 1) 0.4)) 2))))
               (t old)))))))

(defun gojo-splash--particles (cv cx cy r tt color inward)
  "A ring of sparks around CX, CY: falling in if INWARD (Blue pulls),
flying out otherwise (Red pushes)."
  (let ((asp (gojo-splash--canvas-aspect cv)))
    (dotimes (i 16)
      (let* ((f (mod (+ (* tt 1.3) (* i 0.37)) 1.0))
             (k (if inward f (- 1 f)))
             (rho (* r (if inward (+ 1.2 (* 3.5 (- 1 f))) (+ 1.1 (* 3.5 f)))))
             (theta (+ (* i (/ float-pi 8)) (* tt (if inward 1.6 -1.2)))))
        (gojo-splash--light cv (floor (+ cx (* rho (cos theta))))
                            (floor (+ cy (/ (* rho (sin theta)) asp)))
                            color (* 0.9 k))))))

;;;; The cutscene

(defun gojo-splash--phase (tt a b)
  "How far TT is through A..B, from 0 to 1."
  (min 1.0 (max 0.0 (/ (- tt a) (float (- b a))))))

(defun gojo-splash--ease (p)
  "Ease out: fast, then settling."
  (- 1 (expt (- 1 (min 1.0 (max 0.0 p))) 3)))

(defun gojo-splash--lerp (a b p)
  (+ a (* (- b a) p)))

(defvar gojo-splash--stars nil
  "Stars as (X Y PHASE), X and Y from 0 to 1.")

(defun gojo-splash--stars ()
  (or gojo-splash--stars
      (setq gojo-splash--stars
            (cl-loop repeat 170
                     collect (list (/ (random 10000) 10000.0)
                                   (/ (random 10000) 10000.0)
                                   (/ (random 6283) 1000.0))))))

(defun gojo-splash--draw (cv tt &optional clock)
  "Paint the cutscene at story time TT (0 to 5 seconds) onto CV.
CLOCK (default TT) keeps running while the story is held: the stars
twinkle by it.

  0.0  stars; Gojo, blindfolded
  0.9  the blindfold comes up: the Six Eyes glow
  1.0  Blue gathers at the left hand, pulling sparks in
  1.8  Red at the right, pushing them out
  2.6  both fly to the outstretched hand and collide
  3.2  Hollow Purple, crackling; the sky dims
  3.7  fired: the ball tears across the screen, the beam behind it
  4.4  the purple floods everything
  4.75 fade to black"
  (let* ((w (gojo-splash--canvas-w cv))
         (h (gojo-splash--canvas-h cv))
         (asp (gojo-splash--canvas-aspect cv))
         (cells (gojo-splash--canvas-cells cv))
         ;; Layout: sprite scale and position; ball sizes follow the screen.
         (s (max 1 (round (* 0.5 h) 21)))
         (x0 (round (- (* w 0.25) (* 9 s))))
         (y0 (round (- (* h 0.55) (* 10.5 s))))
         (rr (max (* 2.2 s) (* 0.06 h asp)))         ; Blue / Red radius
         (shake (if (and (>= tt 3.7) (< tt 4.1)) (lambda () (1- (random 3))) #'ignore))
         (sx (or (funcall shake) 0))
         (sy (or (funcall shake) 0))
         (x0 (+ x0 sx)) (y0 (+ y0 sy))
         (blue0 (cons (- x0 rr 1) (+ y0 (* 11 s))))
         (red0 (cons (+ x0 (* 18 s) rr 1) (+ y0 (* 11 s))))
         (mx (+ x0 (* 24 s) (* 1.9 rr) 1))
         (my (+ y0 (* 16 s)))
         (dim (* 0.6 (gojo-splash--phase tt 3.2 3.5))))
    ;; Sky: a gradient, darker while Purple charges.
    (dotimes (y h)
      (let ((c (gojo-splash--mix (gojo-splash--mix gojo-splash--sky-top gojo-splash--bg
                                                   (/ y (float h)))
                                 0 dim)))
        (cl-fill cells c :start (* y w) :end (* (1+ y) w))))
    ;; Stars twinkle.
    (dolist (st (gojo-splash--stars))
      (let* ((x (floor (* (nth 0 st) w)))
             (y (floor (* (nth 1 st) h)))
             (b (* (- 1 dim) (+ 0.25 (* 0.75 (+ 0.5 (* 0.5 (sin (+ (* (or clock tt) 2.5)
                                                                     (nth 2 st))))))))))
        (gojo-splash--light cv x y #xe9d5ff b)
        (when (> (nth 2 st) 5.6)            ; a few big ones get a cross
          (dolist (d '((1 . 0) (-1 . 0) (0 . 1) (0 . -1)))
            (gojo-splash--light cv (+ x (car d)) (+ y (cdr d)) #xc4b5fd (* 0.35 b))))))
    ;; Cursed-energy sparkles around him.
    (when (< tt 3.7)
      (dotimes (_ 12)
        (gojo-splash--light cv (+ x0 -4 (random (+ (* 18 s) 9)))
                            (+ y0 -3 (random (+ (* 21 s) 5)))
                            gojo-splash--aura (/ (+ 30 (random 70)) 100.0))))
    ;; Gojo.
    (let ((rows (alist-get (if (< tt 0.9) 'gojo 'gojo-peek) cursed-gotchi--sprites)))
      (gojo-splash--sprite cv (if (>= tt 2.6) (gojo-splash--pointing rows) rows) x0 y0 s))
    ;; The Six Eyes.
    (when (and (>= tt 0.9) (< tt 4.4))
      (let ((g (* (gojo-splash--ease (gojo-splash--phase tt 0.9 1.2))
                  (+ 0.6 (* 0.25 (sin (* tt 9)))))))
        (dolist (ex (list (+ x0 (* 4.8 s)) (+ x0 (* 13.2 s))))
          (gojo-splash--orb cv ex (+ y0 (* 9 s)) (* 0.7 s)
                            gojo-splash--blue gojo-splash--blue-core 2.5 g))))
    ;; Blue and Red: gather, then fly together.
    (when (and (>= tt 1.0) (< tt 3.2))
      (let* ((p (gojo-splash--phase tt 2.6 3.2))
             (p (* p p (- 3 (* 2 p))))       ; ease in and out
             (bob (* 0.6 (sin (* tt 6))))
             (bx (gojo-splash--lerp (car blue0) mx p))
             (by (- (gojo-splash--lerp (cdr blue0) my p)
                    (* (sin (* float-pi p)) (+ (* 11 s) rr 2)) ; over his head
                    bob))
             (qx (gojo-splash--lerp (car red0) mx p))
             (qy (+ (- (gojo-splash--lerp (cdr red0) my p) (* (sin (* float-pi p)) 2 s)) bob))
             (rb (* rr (gojo-splash--ease (gojo-splash--phase tt 1.0 1.5))))
             (rq (* rr (gojo-splash--ease (gojo-splash--phase tt 1.8 2.3)))))
        (when (< tt 2.6)
          (gojo-splash--particles cv bx by rr tt gojo-splash--blue-core t))
        (gojo-splash--orb cv bx by rb gojo-splash--blue gojo-splash--blue-core)
        (when (>= tt 1.8)
          (when (< tt 2.6)
            (gojo-splash--particles cv qx qy rr tt #xfdba74 nil))
          (gojo-splash--orb cv qx qy rq gojo-splash--red gojo-splash--red-core))))
    ;; Hollow Purple, charging.
    (when (and (>= tt 3.2) (< tt 3.7))
      (let* ((r (* rr (gojo-splash--lerp 1.2 1.9 (gojo-splash--ease (gojo-splash--phase tt 3.2 3.6)))
                   (+ 1 (* 0.08 (sin (* tt 40))))))
             (left (- 1 (gojo-splash--phase tt 3.2 3.5)))) ; Blue and Red, swallowed
        (when (> left 0)
          (dolist (o (list (cons 0 gojo-splash--blue) (cons float-pi gojo-splash--red)))
            (let ((a (+ (car o) (* tt 14))))
              (gojo-splash--orb cv (+ mx (* 1.3 r (cos a))) (+ my (/ (* 1.3 r (sin a)) asp))
                                (* 0.45 rr left) (cdr o) #xffffff 1.2 0.7))))
        (gojo-splash--orb cv mx my r gojo-splash--purple gojo-splash--purple-core 1.8 0.9)
        ;; Crackles of energy off the surface.
        (dotimes (_ 7)
          (let ((a (/ (random 6283) 1000.0))
                (len (* r (+ 0.5 (/ (random 100) 90.0)))))
            (cl-loop for k from 0 to (ceiling len)
                     for d = (+ r k)
                     do (gojo-splash--light cv (floor (+ mx (* d (cos a))))
                                            (floor (+ my (/ (* d (sin a)) asp)))
                                            #xe9d5ff (- 1 (/ k (max 1.0 len)))))))))
    ;; Fired.
    (when (and (>= tt 3.7) (< tt 4.4))
      (let* ((p (gojo-splash--phase tt 3.7 4.3))
             (q (* p p))
             (rend (* 0.55 h asp))
             (rb (gojo-splash--lerp (* 1.9 rr) rend q))
             (ox (gojo-splash--lerp mx (+ w rend) q)))
        (gojo-splash--beam cv (+ x0 (* 24 s)) ox my (* 0.8 rr) (* 0.9 rb) tt)
        (gojo-splash--orb cv ox my rb gojo-splash--purple gojo-splash--purple-core 0.8 0.9)))
    ;; The flood: the beam swells until it fills the screen.
    (when (>= tt 4.4)
      (let* ((p (gojo-splash--ease (gojo-splash--phase tt 4.4 4.75)))
             (full (* 1.15 asp (max my (- h my))))
             (hh (gojo-splash--lerp (* 0.5 h asp) full p)))
        (dotimes (y h)
          (let ((d (/ (abs (* asp (- (+ y 0.5) my))) hh)))
            (when (< d 1)
              (cl-fill cells
                       (gojo-splash--mix
                        (gojo-splash--mix gojo-splash--purple gojo-splash--purple-core
                                          (expt (- 1 d) 1.5))
                        gojo-splash--deep (* 0.8 p))
                       :start (* y w) :end (* (1+ y) w)))))))
    ;; Flashes when Blue meets Red and when Purple fires, then the fade.
    (gojo-splash--flash cv #xc084fc
                        (cond ((and (>= tt 3.2) (< tt 3.35)) (* 0.8 (- 1 (gojo-splash--phase tt 3.2 3.35))))
                              ((and (>= tt 3.7) (< tt 3.85)) (* 1.1 (- 1 (gojo-splash--phase tt 3.7 3.85))))
                              (t 0)))
    (gojo-splash--wash cv 0 (gojo-splash--phase tt 4.75 5.0))
    cv))

(defconst gojo-splash--spinner ["·" "✢" "✳" "✶" "✻" "✽" "✻" "✶" "✳" "✢"]
  "Claude's thinking spinner, there and back.")

(defun gojo-splash--caption (tt name)
  "The big caption at story time TT, as (TEXT . COLOUR), or nil.
NAME is the pet's name."
  (cond ((< tt 1.0)
         (cons (concat (mapconcat #'string (upcase name) " ") "   ·   THE STRONGEST") #xc4b5fd))
        ((< tt 1.8) (cons "術式順転「蒼」   Cursed Technique Lapse: Blue" gojo-splash--blue))
        ((< tt 2.6) (cons "術式反転「赫」   Reversal: Red" gojo-splash--red))
        ((< tt 4.4) (cons "虚式「茈」   Hollow Technique: Purple" #xc084fc))))

(defun gojo-splash--shimmer (text tt)
  "TEXT in grey with a light sweeping across it, as Claude does while it works."
  (let ((pos (- (mod (* tt 14) (+ (length text) 10)) 5))
        (out (copy-sequence text)))
    (dotimes (i (length text))
      (let ((k (max 0.0 (- 1 (/ (abs (- i pos)) 3.0)))))
        (put-text-property i (1+ i) 'face
                           (list :foreground (gojo-splash--hex (gojo-splash--mix #x6b6485 #xf5f3ff k)))
                           out)))
    out))

;;;; Drawing into the buffer

(defvar gojo-splash--faces (make-hash-table)
  "Colour -> face, so each colour's face is made once.")

(defun gojo-splash--face (c)
  (or (gethash c gojo-splash--faces)
      (puthash c (list :background (gojo-splash--hex c) :extend t) gojo-splash--faces)))

(defun gojo-splash--insert-canvas (cv pad)
  "Insert CV's rows at point, PAD screen pixels in from the left.
Runs of one colour become one stretch of spaces (two per pixel).
Colours are rounded to 32 levels a channel so runs are longer."
  (let ((w (gojo-splash--canvas-w cv))
        (cells (gojo-splash--canvas-cells cv)))
    (dotimes (y (gojo-splash--canvas-h cv))
      (let ((i (* y w))
            (end (* (1+ y) w)))
        (when (> pad 0)
          (insert (propertize " " 'display `(space :width (,pad))
                              'face (gojo-splash--face (logand (aref cells i) #xf8f8f8)))))
        (let (c)
          (while (< i end)
            (setq c (logand (aref cells i) #xf8f8f8))
            (let ((j (1+ i))
                  (start (point)))
              (while (and (< j end) (= (logand (aref cells j) #xf8f8f8) c))
                (setq j (1+ j)))
              (insert-char ?\s (* 2 (- j i)))
              (put-text-property start (point) 'face (gojo-splash--face c))
              (setq i j)))
          ;; The newline carries the last colour to the window's edge.
          (insert (propertize "\n" 'face (gojo-splash--face c))))))))

;;;; Playing it in a child frame

(cl-defstruct (gojo-splash--run (:copier nil))
  parent child timer start on-done
  buffer art        ; the art and its caption: buffer and window
  status status-win ; the status line under it: buffer and window.  Apart, so
                    ; turning the spinner doesn't redraw the art (~1 ms, not ~30)
  status-bg         ; the status line's background colour
  resume            ; (WALL-TIME . STORY-TIME) the story runs on from; nil while held
  last              ; when a frame was last drawn
  drawn drawn-at    ; the story time the art was last drawn at, and when
  size              ; (WIDTH HEIGHT CHAR-W CHAR-H) the cover was fitted to
  canvas pad        ; the canvas, and its left margin in screen pixels
  scale remaps      ; font height factor in the buffers, and their face remappings
  cap-h stat-h      ; heights of the two caption lines, in screen pixels
  widths            ; caption text -> width in screen pixels
  name)

(defvar gojo-splash--runs nil
  "Running cutscenes, one per covered frame.")

(define-derived-mode gojo-splash-mode special-mode "Hollow-Purple"
  "Buffer of the Hollow Purple cutscene."
  (setq-local mode-line-format nil
              header-line-format nil
              tab-line-format nil
              cursor-type nil
              cursor-in-non-selected-windows nil
              truncate-lines t
              line-spacing 0
              show-trailing-whitespace nil
              indicate-empty-lines nil
              indicate-buffer-boundaries nil
              display-line-numbers nil
              left-margin-width 0
              right-margin-width 0
              global-hl-line-mode nil)
  (buffer-disable-undo))

(defun gojo-splash--width (run text)
  "TEXT's width in screen pixels as the cover shows it (measured once)."
  (let ((key (concat (substring-no-properties text) "\0"
                     (format "%s" (get-text-property 0 'face text)))))
    (or (gethash key (gojo-splash--run-widths run))
        (puthash key
                 (with-current-buffer (gojo-splash--run-buffer run)
                   (let ((inhibit-read-only t))
                     (save-excursion
                       (goto-char (point-max))
                       (let ((start (point)))
                         (insert "\n" text)
                         (prog1 (car (window-text-pixel-size
                                      (gojo-splash--run-art run) (1+ start) (point)))
                           (delete-region start (point)))))))
                 (gojo-splash--run-widths run)))))

(defun gojo-splash--caption-face (run size)
  "Face attributes for caption text SIZE times the frame's normal font."
  (list :height (/ size (gojo-splash--run-scale run))))

(defun gojo-splash--measure (run)
  "Fit the canvas to the cover's windows: how many art pixels fit, under
them the status line's window, as high as that line."
  (let* ((win (gojo-splash--run-art run))
         (inhibit-read-only t))
    (with-current-buffer (gojo-splash--run-buffer run)
      (erase-buffer)
      (clrhash (gojo-splash--run-widths run))
      (insert "  \n")
      (let* ((px (window-text-pixel-size win 1 3))
             (pw (if (> (car px) 0) (car px) (* 2 (window-font-width win))))
             (ph (if (> (cdr px) 0) (cdr px) (window-font-height win)))
             (cap (window-text-pixel-size
                   win 4 (progn (insert (propertize "Ag蒼" 'face (gojo-splash--caption-face run 1.6)))
                                (point))))
             (stat (window-text-pixel-size
                    win (progn (insert "\n") (point))
                    (progn (insert (propertize "Ag✻" 'face (gojo-splash--caption-face run 1.1)))
                           (point))))
             (cap-h (round (* 1.5 (max ph (cdr cap)))))
             (status (gojo-splash--run-status-win run))
             (stat-h (let ((want (round (* 1.3 (max ph (cdr stat)))))
                           (window-resize-pixelwise t))
                       (ignore-errors
                         (window-resize status (- want (window-pixel-height status)) nil t t))
                       ;; The line fills its window, whatever height it got.
                       (window-body-height status t)))
             (bw (window-body-width win t))
             (bh (window-body-height win t))
             (w (max 8 (/ bw pw)))
             (h (max 8 (/ (- bh cap-h) ph))))
        (erase-buffer)
        (setf (gojo-splash--run-canvas run) (gojo-splash--canvas-create w h (/ ph (float pw)))
              (gojo-splash--run-pad run) (/ (- bw (* w pw)) 2)
              ;; The caption takes the pixels the art leaves over: no strip
              ;; of another colour between it and the status line.
              (gojo-splash--run-cap-h run) (max cap-h (- bh (* h ph)))
              (gojo-splash--run-stat-h run) stat-h)))))

(defun gojo-splash--scale (run)
  "Shrink the cover's font so art pixels are about `gojo-splash-pixel-size'
wide, and paint its empty space night-sky colour (themes loading under it
would otherwise repaint it)."
  (let ((scale (min 1.0 (max 0.3 (/ gojo-splash-pixel-size
                                    (* 2.0 (frame-char-width (gojo-splash--run-child run))))))))
    (setf (gojo-splash--run-scale run) scale)
    (dolist (cookie (gojo-splash--run-remaps run))
      (with-current-buffer (car cookie)
        (face-remap-remove-relative (cdr cookie))))
    (setf (gojo-splash--run-remaps run)
          (cl-loop for buffer in (list (gojo-splash--run-buffer run) (gojo-splash--run-status run))
                   collect (with-current-buffer buffer
                             (cons buffer (face-remap-add-relative
                                           'default :height scale
                                           :background (gojo-splash--hex gojo-splash--bg))))))))

(defun gojo-splash--fit (run)
  "Keep the cover the size of its frame (which may still be maximizing),
and its art fitted to the font (which changes while Emacs starts).
Non-nil if it had to be refitted: everything must be drawn again."
  (let* ((parent (gojo-splash--run-parent run))
         (child (gojo-splash--run-child run))
         (size (list (frame-native-width parent) (frame-native-height parent)
                     (frame-char-width child) (frame-char-height child))))
    (prog1 (unless (equal size (gojo-splash--run-size run))
             (let ((frame-resize-pixelwise t))
               (set-frame-size child (nth 0 size) (nth 1 size) t)
               (set-frame-position child 0 0))
             (setf (gojo-splash--run-size run) size)
             (gojo-splash--scale run)
             (gojo-splash--measure run)
             t)
      ;; Something (a new-frame hook) may have put another buffer there.
      (dolist (wb (list (cons (gojo-splash--run-art run) (gojo-splash--run-buffer run))
                        (cons (gojo-splash--run-status-win run) (gojo-splash--run-status run))))
        (unless (eq (window-buffer (car wb)) (cdr wb))
          (set-window-buffer (car wb) (cdr wb)))))))

(defun gojo-splash--caption-line (run text color size line-h bg)
  "Insert TEXT centred, in COLOR at SIZE times the normal font, on a line
at least LINE-H pixels high, background BG."
  (let* ((face (append (list :background (gojo-splash--hex bg))
                       (gojo-splash--caption-face run size)))
         (s (propertize (or text " ") 'face (append (list :foreground (gojo-splash--hex (or color 0)))
                                                     face)))
         (win (gojo-splash--run-art run))
         (x (max 0 (/ (- (window-body-width win t) (gojo-splash--width run s)) 2))))
    (insert (propertize " " 'display `(space :align-to (,x)) 'face face)
            s
            (propertize "\n" 'face (append face '(:extend t)) 'line-height line-h))))

(defun gojo-splash--status-line (run tt bg)
  "Insert Claude's spinner and a shimmering \"Opening your workspace…\".
TT is the clock: it runs on while the story is held."
  (let* ((face (append (list :background (gojo-splash--hex bg))
                       (gojo-splash--caption-face run 1.1)))
         (text (gojo-splash--shimmer "Opening your workspace…" tt))
         (_ (add-face-text-property 0 (length text) face t text))
         (glyph (propertize (aref gojo-splash--spinner (mod (floor (* tt 9)) 10))
                            'face (append (list :foreground (gojo-splash--hex gojo-splash--claude))
                                          face)))
         (win (gojo-splash--run-art run))
         (tw (gojo-splash--width run (propertize (substring-no-properties text) 'face face)))
         (x (max 0 (/ (- (window-body-width win t) tw) 2)))
         (gap (round (* 2.2 (/ (gojo-splash--width run (propertize "MM" 'face face)) 2.0)))))
    (insert (propertize " " 'display `(space :align-to (,(max 0 (- x gap)))) 'face face)
            glyph
            (propertize " " 'display `(space :align-to (,x)) 'face face)
            text
            (propertize "\n" 'face (append face '(:extend t))
                        'line-height (gojo-splash--run-stat-h run)))))

(defun gojo-splash--render (run tt &optional clock)
  "Draw story time TT into the cover.  CLOCK (default TT) runs on while
the story is held: stars, spinner and shimmer move by it."
  (let* ((cv (gojo-splash--run-canvas run))
         (clock (or clock tt))
         (inhibit-read-only t))
    (gojo-splash--draw cv tt clock)
    (with-current-buffer (gojo-splash--run-buffer run)
      (erase-buffer)
      (gojo-splash--insert-canvas cv (gojo-splash--run-pad run))
      ;; Captions sit on the colour of the canvas's bottom edge.
      (let ((bg (logand (gojo-splash--at cv (/ (gojo-splash--canvas-w cv) 2)
                                         (1- (gojo-splash--canvas-h cv)))
                        #xf8f8f8))
            (cap (gojo-splash--caption tt (gojo-splash--run-name run))))
        (gojo-splash--caption-line run (car cap) (cdr cap) 1.6 (gojo-splash--run-cap-h run) bg)
        (setf (gojo-splash--run-status-bg run) bg))
      (goto-char (point-min)))
    (setf (gojo-splash--run-drawn run) tt
          (gojo-splash--run-drawn-at run) (float-time))
    (set-window-start (gojo-splash--run-art run) 1 t)
    (gojo-splash--render-status run clock)))

(defun gojo-splash--render-status (run clock)
  "Draw the status line at CLOCK."
  (let ((inhibit-read-only t))
    (with-current-buffer (gojo-splash--run-status run)
      (erase-buffer)
      (gojo-splash--status-line run clock (gojo-splash--run-status-bg run))
      (goto-char (point-min)))
    (set-window-start (gojo-splash--run-status-win run) 1 t)))

(defun gojo-splash--rate ()
  "Story seconds per real second."
  (/ 5.0 (max 0.1 gojo-splash-duration)))

(defun gojo-splash--clock (run &optional now)
  "Story seconds since RUN started, held or not."
  (* (gojo-splash--rate) (- (or now (float-time)) (gojo-splash--run-start run))))

(defun gojo-splash--story-time (run &optional now)
  "Seconds into the 5-second story, scaled to `gojo-splash-duration'.
A held story waits at `gojo-splash-hold-at'."
  (let ((resume (gojo-splash--run-resume run)))
    (if resume
        (+ (cdr resume) (* (gojo-splash--rate) (- (or now (float-time)) (car resume))))
      gojo-splash-hold-at)))

(defun gojo-splash--release-run (run)
  "Let RUN's story go on from where it is."
  (unless (gojo-splash--run-resume run)
    (let ((now (float-time)))
      (setf (gojo-splash--run-resume run)
            (cons now (gojo-splash--story-time run now))))))

(defvar gojo-splash--ticking nil
  "Non-nil while a frame is drawn: no frame starts inside another.")

(defconst gojo-splash--held-art-interval 0.2
  "While the story is held, the stars twinkle at most this often (seconds).")

(defun gojo-splash--art-due-p (run tt now)
  "Non-nil if RUN's art must be drawn again at story time TT.
While the story is held, the art only twinkles: not at all during startup,
whose loading each drawing would slow down, and a few times a second
after it.  The spinner turns every frame either way."
  (or (not (eql tt (gojo-splash--run-drawn run)))
      (and after-init-time
           (>= (- now (or (gojo-splash--run-drawn-at run) 0))
               gojo-splash--held-art-interval))))

(defun gojo-splash--tick (run)
  "Draw RUN's next frame, or end it."
  (unless gojo-splash--ticking
    (let ((gojo-splash--ticking t))
      (condition-case err
          (progn
            (when (and (null (gojo-splash--run-resume run))
                       (> (- (float-time) (gojo-splash--run-start run)) gojo-splash-hold-max))
              (gojo-splash--release-run run))
            (let* ((now (float-time))
                   (tt (gojo-splash--story-time run now)))
              (if (or (>= tt 5.0)
                      (not (frame-live-p (gojo-splash--run-child run)))
                      (not (frame-live-p (gojo-splash--run-parent run))))
                  (gojo-splash--finish run)
                (if (or (gojo-splash--fit run)
                        (gojo-splash--art-due-p run tt now))
                    (gojo-splash--render run tt (gojo-splash--clock run now))
                  (gojo-splash--render-status run (gojo-splash--clock run now)))
                (setf (gojo-splash--run-last run) now))))
        (error (message "gojo-splash: %s" (error-message-string err))
               (gojo-splash--finish run))))))

(defun gojo-splash--tick-on-load (&rest _)
  "While files load (all of startup), timers can't run: draw a frame now
and then from here, and put it on screen."
  (when (and gojo-splash--runs (not gojo-splash--ticking))
    (let ((now (float-time))
          (drawn nil))
      (dolist (run (copy-sequence gojo-splash--runs))
        (when (>= (- now (or (gojo-splash--run-last run) 0))
                  (/ 1.0 (max 1 gojo-splash-load-fps)))
          (gojo-splash--tick run)
          (setq drawn t)))
      (when drawn (redisplay)))))

(defun gojo-splash--make-way ()
  "Something asks a question in the minibuffer: the cover would hide it."
  (gojo-splash-stop))

(defun gojo-splash--hooks ()
  "Hook in while cutscenes run, out when none is left."
  (if gojo-splash--runs
      (progn (add-hook 'after-load-functions #'gojo-splash--tick-on-load)
             (add-hook 'minibuffer-setup-hook #'gojo-splash--make-way))
    (remove-hook 'after-load-functions #'gojo-splash--tick-on-load)
    (remove-hook 'minibuffer-setup-hook #'gojo-splash--make-way)))

(defun gojo-splash--finish (run)
  "Take the cover away and call the run's ON-DONE."
  (when (timerp (gojo-splash--run-timer run))
    (cancel-timer (gojo-splash--run-timer run)))
  (setq gojo-splash--runs (delq run gojo-splash--runs))
  (gojo-splash--hooks)
  (when (frame-live-p (gojo-splash--run-child run))
    (delete-frame (gojo-splash--run-child run) t))
  (dolist (buffer (list (gojo-splash--run-buffer run) (gojo-splash--run-status run)))
    (when (buffer-live-p buffer)
      (kill-buffer buffer)))
  (when (gojo-splash--run-on-done run)
    (condition-case err
        (funcall (gojo-splash--run-on-done run))
      (error (message "gojo-splash: %s" (error-message-string err))))))

(defun gojo-splash--make-cover (run)
  "A borderless child frame over RUN's parent, not yet visible: the art's
window, and under it the status line's."
  (let* ((parent (gojo-splash--run-parent run))
         (child (with-selected-frame parent
                 (make-frame
                  `((parent-frame . ,parent)
                    (minibuffer . ,(minibuffer-window parent))
                    (client . nil)           ; not one of emacsclient's frames
                    (name . "Hollow Purple")
                    (left . 0) (top . 0) (width . 20) (height . 10)
                    (visibility . nil)
                    (fullscreen . nil)
                    (undecorated . t) (no-accept-focus . t) (no-focus-on-map . t)
                    (no-other-frame . t) (unsplittable . t) (skip-taskbar . t)
                    (no-special-glyphs . t) (desktop-dont-save . t)
                    (persp-ignore-wconf . t)
                    (border-width . 0) (internal-border-width . 0)
                    (child-frame-border-width . 0)
                    (left-fringe . 0) (right-fringe . 0)
                    (vertical-scroll-bars . nil) (horizontal-scroll-bars . nil)
                    (menu-bar-lines . 0) (tool-bar-lines . 0) (tab-bar-lines . 0)
                    (line-spacing . 0) (cursor-type . nil)
                    (right-divider-width . 0) (bottom-divider-width . 0)
                    (background-color . ,(gojo-splash--hex gojo-splash--bg))))))
         (art (frame-root-window child))
         (status (split-window art nil 'below)))
    (setf (gojo-splash--run-child run) child
          (gojo-splash--run-art run) art
          (gojo-splash--run-status-win run) status)
    (dolist (wb (list (cons art (gojo-splash--run-buffer run))
                      (cons status (gojo-splash--run-status run))))
      (set-window-buffer (car wb) (cdr wb))
      (set-window-dedicated-p (car wb) t)
      (set-window-fringes (car wb) 0 0)
      (set-window-margins (car wb) 0 0))
    child))

(defconst gojo-splash--hot
  '(gojo-splash--mix gojo-splash--add gojo-splash--put gojo-splash--light
    gojo-splash--each gojo-splash--wash gojo-splash--flash gojo-splash--orb gojo-splash--sprite
    gojo-splash--beam gojo-splash--particles gojo-splash--draw
    gojo-splash--insert-canvas)
  "Functions run thousands of times a frame.")

(defun gojo-splash--compile-hot ()
  "Byte-compile the per-frame functions if this file was loaded as source.
Interpreted, a frame takes 3-4 times longer (~40 ms instead of ~11 ms);
compiling them takes ~35 ms, once."
  (dolist (f gojo-splash--hot)
    (unless (compiled-function-p (symbol-function f))
      (byte-compile f))))

(defun gojo-splash--pet-name ()
  "The pet's name, read from its save file if the pet isn't loaded yet."
  (or (and cursed-gotchi--state (cursed-gotchi--get :name))
      (plist-get (cursed-gotchi--read-state-file) :name)
      cursed-gotchi-default-name))

;;;###autoload
(defun gojo-splash-start (&optional frame on-done hold)
  "Cover FRAME (default: the selected one) with the Hollow Purple cutscene.
Call ON-DONE, with no arguments, once the cover is gone.  With HOLD, wait
on the opening shot until `gojo-splash-release' (or `gojo-splash-hold-max'
seconds).  Returns non-nil if it started; on a text terminal, or if FRAME
is already covered, it doesn't, and ON-DONE is called right away."
  (let ((frame (or frame (selected-frame))))
    (if (or (not (frame-live-p frame))
            (not (display-graphic-p frame))
            (cl-find frame gojo-splash--runs :key #'gojo-splash--run-parent))
        (progn (when on-done (funcall on-done)) nil)
      (let* ((buffer (generate-new-buffer " *hollow-purple*"))
             (status (generate-new-buffer " *hollow-purple-status*"))
             (run (make-gojo-splash--run
                   :parent frame :buffer buffer :status status :on-done on-done
                   :widths (make-hash-table :test #'equal)
                   :name (gojo-splash--pet-name))))
        (condition-case err
            (progn
              (gojo-splash--compile-hot)
              (dolist (b (list buffer status))
                (with-current-buffer b (gojo-splash-mode)))
              (gojo-splash--make-cover run)
              (setf (gojo-splash--run-start run) (float-time))
              (unless hold
                (setf (gojo-splash--run-resume run) (cons (gojo-splash--run-start run) 0.0)))
              (gojo-splash--fit run)
              (gojo-splash--render run 0)
              (setf (gojo-splash--run-last run) (float-time))
              (make-frame-visible (gojo-splash--run-child run))
              (push run gojo-splash--runs)
              (gojo-splash--hooks)
              (setf (gojo-splash--run-timer run)
                    (run-with-timer (/ 1.0 gojo-splash-fps) (/ 1.0 gojo-splash-fps)
                                    #'gojo-splash--tick run))
              t)
          (error
           (message "gojo-splash: couldn't start: %s" (error-message-string err))
           (gojo-splash--finish run)
           nil))))))

(defun gojo-splash-covering-p (frame)
  "Non-nil if a cutscene covers FRAME."
  (and (cl-find frame gojo-splash--runs :key #'gojo-splash--run-parent) t))

(defun gojo-splash-release (&optional frame)
  "Let the held cutscene covering FRAME (default: every one) play on."
  (dolist (run gojo-splash--runs)
    (when (or (null frame) (eq frame (gojo-splash--run-parent run)))
      (gojo-splash--release-run run))))

(defun gojo-splash-stop (&optional frame)
  "End the cutscene covering FRAME (default: every one) now."
  (interactive)
  (dolist (run (copy-sequence gojo-splash--runs))
    (when (or (null frame) (eq frame (gojo-splash--run-parent run)))
      (gojo-splash--finish run))))

;;;###autoload
(defun gojo-splash ()
  "Watch the Hollow Purple cutscene over this frame."
  (interactive)
  (unless (display-graphic-p)
    (user-error "The cutscene needs a graphical frame"))
  (gojo-splash-start (selected-frame)))

(provide 'gojo-splash)
;;; gojo-splash.el ends here
