;;; gojo-splash-test.el --- Tests for gojo-splash.el -*- lexical-binding: t; -*-

;; make -C quirky test-el

;;; Code:

(require 'ert)
(require 'gojo-splash)

(defun gojo-splash-test--count (cv pred)
  "How many pixels of CV satisfy PRED."
  (cl-count-if pred (gojo-splash--canvas-cells cv)))

(defun gojo-splash-test--hue (c)
  "Which of red, green, blue is strongest in C."
  (let ((r (gojo-splash--r c)) (g (gojo-splash--g c)) (b (gojo-splash--b c)))
    (cond ((and (> r 150) (> b 150) (< g (min r b))) 'purple)
          ((and (> b 180) (< r 120)) 'blue)
          ((and (> r 180) (< b 140) (< g 140)) 'red)
          (t nil))))

(ert-deftest gojo-splash-colours ()
  (should (= (gojo-splash--mix #x000000 #xffffff 0.5) #x808080))
  (should (= (gojo-splash--mix #x102030 #xffffff 0) #x102030))
  (should (= (gojo-splash--add #xf0f0f0 #x202020 1) #xffffff))
  (should (equal (gojo-splash--hex #x0a0b0c) "#0a0b0c")))

(ert-deftest gojo-splash-pointing-pose ()
  "The stretched arm makes every row 24 wide; the hand is at the end."
  (let ((rows (gojo-splash--pointing (alist-get 'gojo cursed-gotchi--sprites))))
    (should (= (length rows) 21))
    (should (cl-every (lambda (r) (= (length r) 24)) rows))
    (should (string-suffix-p "SS" (nth 15 rows)))
    (should (string-suffix-p "SS" (nth 16 rows)))))

(ert-deftest gojo-splash-story ()
  "Gojo, then Blue and Red, then Purple fills the screen, then black."
  (let ((cv (gojo-splash--canvas-create 160 69 1.2))
        (hair (string-to-number "f1f5f9" 16)))
    (gojo-splash--draw cv 0.3)
    (should (> (gojo-splash-test--count cv (lambda (c) (= c hair))) 20))
    (should (< (gojo-splash-test--count cv (lambda (c) (eq (gojo-splash-test--hue c) 'blue))) 30))
    (gojo-splash--draw cv 2.2)
    (should (> (gojo-splash-test--count cv (lambda (c) (eq (gojo-splash-test--hue c) 'blue))) 15))
    (should (> (gojo-splash-test--count cv (lambda (c) (eq (gojo-splash-test--hue c) 'red))) 15))
    (gojo-splash--draw cv 4.1)              ; the beam crosses the screen
    (should (> (gojo-splash-test--count cv (lambda (c) (eq (gojo-splash-test--hue c) 'purple)))
               (/ (* 160 69) 10)))
    (gojo-splash--draw cv 4.74)             ; flooded
    (should (> (gojo-splash-test--count cv (lambda (c) (> (gojo-splash--b c) 100)))
               (* 0.9 160 69)))
    (gojo-splash--draw cv 5.0)              ; faded out
    (should (= (gojo-splash-test--count cv (lambda (c) (/= c 0))) 0))))

(ert-deftest gojo-splash-captions ()
  (should (string-match-p "N O M I" (car (gojo-splash--caption 0.2 "Nomi"))))
  (should (string-match-p "Blue" (car (gojo-splash--caption 1.2 "Nomi"))))
  (should (string-match-p "Red" (car (gojo-splash--caption 2.0 "Nomi"))))
  (should (string-match-p "Purple" (car (gojo-splash--caption 3.0 "Nomi"))))
  (should-not (gojo-splash--caption 4.6 "Nomi"))
  (let ((s (gojo-splash--shimmer "Opening" 0.5)))
    (should (equal (substring-no-properties s) "Opening"))
    (should (get-text-property 0 'face s))))

(ert-deftest gojo-splash-insert-canvas ()
  "Two spaces per pixel, a line per row, runs of one colour merged."
  (let ((cv (gojo-splash--canvas-create 30 6 1.2)))
    (gojo-splash--draw cv 1.5)
    (with-temp-buffer
      (gojo-splash--insert-canvas cv 0)
      (should (= (count-lines (point-min) (point-max)) 6))
      (goto-char (point-min))
      (dotimes (_ 6)
        (should (= (- (line-end-position) (line-beginning-position)) 60))
        (forward-line 1)))
    ;; A one-colour canvas is one stretch of spaces per row.
    (cl-fill (gojo-splash--canvas-cells cv) #x112233)
    (with-temp-buffer
      (gojo-splash--insert-canvas cv 0)
      (goto-char (point-min))
      (should-not (text-property-not-all 1 62 'face (get-text-property 1 'face))))))

(ert-deftest gojo-splash-needs-a-graphical-frame ()
  "On a text terminal nothing starts, and ON-DONE still runs."
  (let ((done nil))
    (should-not (gojo-splash-start (selected-frame) (lambda () (setq done t))))
    (should done)
    (should-not gojo-splash--runs)))

;; Story times are compared to within this.
(defun gojo-splash-test--near (a b) (< (abs (- a b)) 1e-6))

(ert-deftest gojo-splash-hold-and-release ()
  "Held, the story waits at the opening shot while the clock runs on;
released, it goes on from there."
  (let* ((gojo-splash-duration 5.0)
         (gojo-splash-hold-at 0.85)
         (run (make-gojo-splash--run :start 100.0)))
    (should (gojo-splash-test--near (gojo-splash--story-time run 100.1) 0.85))
    (should (gojo-splash-test--near (gojo-splash--story-time run 130.0) 0.85))
    (should (gojo-splash-test--near (gojo-splash--clock run 130.0) 30.0))
    (cl-letf (((symbol-function 'float-time) (lambda (&rest _) 130.0)))
      (gojo-splash--release-run run))
    (should (gojo-splash-test--near (gojo-splash--story-time run 131.0) 1.85))
    ;; Releasing again changes nothing.
    (cl-letf (((symbol-function 'float-time) (lambda (&rest _) 140.0)))
      (gojo-splash--release-run run))
    (should (gojo-splash-test--near (gojo-splash--story-time run 131.0) 1.85)))
  ;; Not held: from the start.
  (let* ((gojo-splash-duration 5.0)
         (run (make-gojo-splash--run :start 100.0 :resume (cons 100.0 0.0))))
    (should (gojo-splash-test--near (gojo-splash--story-time run 100.3) 0.3)))
  ;; Twice as long a cutscene runs at half speed.
  (let* ((gojo-splash-duration 10.0)
         (run (make-gojo-splash--run :start 0.0 :resume (cons 0.0 0.0))))
    (should (gojo-splash-test--near (gojo-splash--story-time run 4.0) 2.0))))

(ert-deftest gojo-splash-release-picks-the-frame ()
  (let* ((a (make-gojo-splash--run :parent 'a :start 0.0))
         (b (make-gojo-splash--run :parent 'b :start 0.0))
         (gojo-splash--runs (list a b)))
    (should (gojo-splash-covering-p 'a))
    (should-not (gojo-splash-covering-p 'c))
    (gojo-splash-release 'a)
    (should (gojo-splash--run-resume a))
    (should-not (gojo-splash--run-resume b))
    (gojo-splash-release)
    (should (gojo-splash--run-resume b))))

(ert-deftest gojo-splash-held-art-is-drawn-sparingly ()
  "Held, the art is drawn again only to twinkle, and never during startup."
  (let ((run (make-gojo-splash--run :drawn 0.85 :drawn-at 100.0)))
    (should (gojo-splash--art-due-p run 0.5 100.01))     ; the story moved
    (let ((after-init-time nil))
      (should-not (gojo-splash--art-due-p run 0.85 105.0)))
    (let ((after-init-time '(0 0 0 0)))
      (should-not (gojo-splash--art-due-p run 0.85 100.1))
      (should (gojo-splash--art-due-p run 0.85 100.3)))))

(ert-deftest gojo-splash-hot-functions-compile ()
  (gojo-splash--compile-hot)
  (dolist (f gojo-splash--hot)
    (should (compiled-function-p (symbol-function f)))))

;;; gojo-splash-test.el ends here
