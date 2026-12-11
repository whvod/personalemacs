;;; cursed-gotchi.el --- A cursed-spirit pet that eats your saves -*- lexical-binding: t; -*-

;; Author: whvod
;; Version: 0.1.0
;; Package-Requires: ((emacs "28.1"))
;; Keywords: games
;; URL: https://github.com/whvod/personalemacs

;;; Commentary:

;; A virtual pet that lives in Emacs, themed on Jujutsu Kaisen cursed spirits.
;;
;;   * Saving a file feeds it.  A meal is worth XP; saves inside the cooldown
;;     are only snacks, so spamming :w does not farm levels.
;;   * It gets hungry over time (slower while Emacs is closed: it sleeps).
;;   * It sulks when you use the arrow keys instead of hjkl.
;;   * It levels 1-10 and evolves at 3, 6 and 10:
;;       Cursed Womb (egg) -> Grub -> Inventory Wyrm -> Gojo.
;;
;; Usage:
;;   (require 'cursed-gotchi)
;;   (cursed-gotchi-mode 1)          ; hooks, hunger timer, mode-line face
;;   M-x cursed-gotchi               ; open/close the pet window
;;
;; Keys in the pet window:
;;   p pet   h/j/k/l play   r rename   v preview evolutions
;;   t talk (rubber duck)   D duck mode on/off
;;   d domain expansion     q hide     ? help
;;
;; Rubber duck (opt-in, `D'): after `cursed-gotchi-duck-after' seconds of
;; editing without saving, the pet offers to talk.  `t' asks, every time,
;; whether to send the function at point to an AI server and which one
;; (claude, copilot or personalserver, via ai_backends.py).  Say no and it
;; still asks you questions, offline.
;;
;; Only saves made while you are running a command count as meals, so
;; `auto-save-visited-mode' and other timer-driven saves do not feed it.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'seq)
(require 'json)

(defvar evil-emacs-state-cursor)
(defvar global-hl-line-mode)
(declare-function evil-set-initial-state "evil-core" (mode state))
(declare-function which-function "which-func" ())
(declare-function add-log-current-defun "add-log" ())

;;;; Customization

(defgroup cursed-gotchi nil
  "A cursed-spirit virtual pet that eats your saves."
  :group 'games
  :prefix "cursed-gotchi-")

(defcustom cursed-gotchi-default-name "Nomi"
  "Name given to a freshly hatched curse."
  :type 'string)

(defcustom cursed-gotchi-state-file
  (expand-file-name "cursed-gotchi.eld"
                    (if (boundp 'spacemacs-cache-directory)
                        (symbol-value 'spacemacs-cache-directory)
                      user-emacs-directory))
  "File where the pet's state is kept between sessions."
  :type 'file)

(defcustom cursed-gotchi-hunger-per-hour 20.0
  "Hunger points lost per hour while Emacs is running (full is 100).
While Emacs is closed the pet sleeps and loses half as much."
  :type 'number)

(defcustom cursed-gotchi-meal-size 25
  "Hunger points restored by one meal (a save outside the cooldown)."
  :type 'number)

(defcustom cursed-gotchi-meal-xp 10
  "Base XP for one meal.  Scaled by mood: x1.5 when happy, x0.5 when sad."
  :type 'integer)

(defcustom cursed-gotchi-meal-cooldown 30
  "Seconds after a meal during which further saves are only snacks."
  :type 'number)

(defcustom cursed-gotchi-xp-curve 60
  "XP needed for level N is this times (N-1)^2.  Level 10 is the cap."
  :type 'integer)

(defcustom cursed-gotchi-arrow-penalty 2
  "Mood lost per arrow-key press."
  :type 'number)

(defcustom cursed-gotchi-arrow-exempt-modes
  '(term-mode vterm-mode eat-mode eshell-mode comint-mode)
  "Major modes (and their derivatives) where arrow keys are forgiven.
`eat-mode' is the terminal Claude runs in, where arrows pick menu items.
Arrow keys are always forgiven in the minibuffer."
  :type '(repeat symbol))

(defcustom cursed-gotchi-chatty t
  "When non-nil, the pet complains in the echo area.
That covers arrow keys, hunger, level-ups and evolutions."
  :type 'boolean)

(defcustom cursed-gotchi-popup-on-evolve t
  "When non-nil, pop the pet window up when it evolves."
  :type 'boolean)

(defcustom cursed-gotchi-window-width 54
  "Width of the side window that shows the pet."
  :type 'integer)

(defcustom cursed-gotchi-duck-after 1200
  "Seconds of editing without a save before the rubber duck offers to talk.
Only when duck mode is on (`cursed-gotchi-duck-toggle')."
  :type 'integer)

(defcustom cursed-gotchi-duck-key-hint "SPC o t"
  "How the nudge tells you to start a rubber-duck chat."
  :type 'string)

(defcustom cursed-gotchi-duck-python "python3"
  "Python used to run ai_backends.py."
  :type 'string)

(defcustom cursed-gotchi-duck-effort "low"
  "Claude effort for duck questions (they are short)."
  :type 'string)

(defcustom cursed-gotchi-frame-interval 0.5
  "Seconds between animation frames while the pet window is visible."
  :type 'number)

;;;; Art
;;
;; One character per pixel; each pixel is drawn as two spaces with a
;; background colour.  `.' is transparent.  E is the eye (its colour follows
;; the mood) and k the pupil; both close to D when blinking.

(defconst cursed-gotchi--palette
  '((?P . "#8b5cf6") (?D . "#3b0f78") (?L . "#c4b5fd") (?V . "#a78bfa")
    (?M . "#1a0b2e") (?T . "#f5f5f4") (?R . "#e11d48") (?K . "#0b0b10")
    (?k . "#0b0b10") (?W . "#f1f5f9") (?w . "#a8b4c8") (?S . "#f3d2b3")
    (?s . "#d9a985") (?N . "#1e1b4b") (?n . "#3730a3") (?B . "#38bdf8")
    (?b . "#0ea5e9") (?G . "#cbd5e1") (?g . "#64748b") (?Y . "#fbbf24"))
  "Pixel code -> colour.")

(defconst cursed-gotchi--sprites
  '((egg
     ".....DDDD....."
     "...DDPPPPDD..."
     "..DPLLPPPPPD.."
     ".DPLLPPPPPPPD."
     ".DPLPKKKKPPPD."
     "DPPPKEEEEKPPPD"
     "DPPKEEkkEEKPPD"
     "DPPKEEkkEEKPPD"
     "DPPPKEEEEKPPPD"
     "DPPPPKKKKPPPPD"
     ".DPPPPPPPPPPD."
     ".DPPDPPPPDPPD."
     ".DPDPDPPDPDPD."
     "..DPPPPPPPPD.."
     "...DDPPPPDD..."
     ".....DDDD.....")
    (grub
     "......DDDDDD......"
     "....DDPPPPPPDD...."
     "...DPLLPPPPPPPD..."
     "..DPLLPPPPPPPPPD.."
     "..DPLPPPPPPPPPPD.."
     "..DPPEEkPPPEEkPD.."
     "..DPPEEkPPPEEkPD.."
     "..DPPPPPPPPPPPPD.."
     "..DMMMMMMMMMMMMD.."
     "..DMTMTMMMMTMTMD.."
     "..DMMRRRRRRRRMMD.."
     "..DPMMMTMMTMMMPD.."
     "...DVPPPPPPPPVD..."
     "...DVVVVVVVVVVD.DD"
     "...DPPPPPPPPPPDDPD"
     "....DVVVVVVVVVDPPD"
     ".....DDPPPPPPPPPD."
     ".......DDDDDDDDD..")
    (wyrm
     "......DD......DD......"
     ".....DPD......DPD....."
     "....DPPDDDDDDDDPPD...."
     "...DPPLLPPPPPPPPPPD..."
     "..DPPLLPPPPPPPPPPPPD.."
     "..DPLPPPPPPPPPPPPPPD.."
     "..DPPEEEkPPPPPEEEkPD.."
     "..DPPPEEkPPPPPEEkPPD.."
     "..DPPPPPPPPPPPPPPPPD.."
     "..DMMMMMMMMMMMMMMMMD.."
     "..DMTMTMTMTMTMTMTMMD.."
     ".GDMMRRRRRRRRRRRRMMDG."
     "gGGGGGGGGGGGGGGGGGGGGg"
     ".GDMMRRRRRRRRRRRRMMDG."
     "..DMMTMTMTMTMTMTMTMD.."
     "..DPMMMMMMMMMMMMMMPD.."
     "...DVPPPPPPPPPPPPVD..."
     "...DVVVVVVVVVVVVVVD..."
     "..DPPPPPPPPPPPPPPPPD.."
     ".DPPDVVVVVVVVVVVVDPPD."
     "DPPPPDDDDDDDDDDDDPPPPD"
     ".DDDD............DDDD.")
    (gojo
     "....W....W....W..."
     "....WW..WWW..WW..."
     "...WWWW.WWWWWWW.W."
     "..WWWWWWWWWWWWWWW."
     ".WWWWWWWWWWWWWWWWW"
     ".WWWWWWWWWWWWWWWW."
     "WWwWSSSSSSSSSSWwWW"
     ".KKKKKKKKKKKKKKKK."
     ".KKKKKKKKKKKKKKKK."
     "..wSSSSSSSSSSSSw.."
     "...SSSSSSSSSSSS..."
     "...SSSSSSSsKSSS..."
     "....sSSSSSSSSs...."
     "....NNNNNNNNNN...."
     "..NNNNnNNNNnNNNN.."
     ".NNNNNNNYYNNNNNNN."
     ".NNnNNNNNNNNNNnNN."
     ".SSnNNNNYYNNNNnSS."
     "....NNNNNNNNNN...."
     "....NNNN..NNNN...."
     "....KKKK..KKKK....")
    ;; Gojo's "blink": he lifts the blindfold and the Six Eyes glow.
    (gojo-peek
     "....W....W....W..."
     "....WW..WWW..WW..."
     "...WWWW.WWWWWWW.W."
     "..WWWWWWWWWWWWWWW."
     ".WKKKKKKKKKKKKKKKW"
     ".WKKKKKKKKKKKKKKW."
     "WWwWSSSSSSSSSSWwWW"
     ".WwSSSSSSSSSSSSwW."
     ".wSBBBSSSSSSBBBSw."
     "..wSbBBSSSSbBBSw.."
     "...SSSSSSSSSSSS..."
     "...SSSSSSSsKSSS..."
     "....sSSSSSSSSs...."
     "....NNNNNNNNNN...."
     "..NNNNnNNNNnNNNN.."
     ".NNNNNNNYYNNNNNNN."
     ".NNnNNNNNNNNNNnNN."
     ".SSnNNNNYYNNNNnSS."
     "....NNNNNNNNNN...."
     "....NNNN..NNNN...."
     "....KKKK..KKKK...."))
  "Pixel art for each form.")

(defconst cursed-gotchi--stages
  '((egg  1  "Cursed Womb")
    (grub 3  "Grub")
    (wyrm 6  "Inventory Wyrm")
    (gojo 10 "Gojo"))
  "Evolution forms: (SPRITE MIN-LEVEL NAME).")

(defconst cursed-gotchi--grades
  ["Unregistered" "Grade 4" "Grade 4" "Grade 3" "Grade 3"
   "Grade 2" "Grade 2" "Grade 1" "Special Grade" "The Strongest"]
  "Sorcery grade shown for each level 1-10.")

(defconst cursed-gotchi--moods
  ;; state     kaomoji   eye colour
  '((happy    "(^ω^)" "#facc15")
    (content  "(•ω•)" "#fde68a")
    (hungry   "(°o°)" "#fb923c")
    (sulking  "(¬_¬)" "#9ca3af")
    (sad      "(;ω;)" "#93c5fd")
    (starving "(×_×)" "#ef4444"))
  "Mood -> (FACE EYE-COLOUR).")

(defconst cursed-gotchi--lines
  '((happy
     "Nah, I'd save."
     "Cursed energy: stable. Buffers: saved."
     "hjkl is a binding vow and you're keeping it."
     "Every :w is a little feast."
     "Full of cursed energy and fresh commits.")
    (content
     "Save something. I'm peckish."
     "I live in your after-save-hook. It's cozy."
     "C-x C-s is my love language."
     "That unsaved buffer is staring at me.")
    (hungry
     "Feed me a :w ..."
     "Cursed energy running low. Save a file."
     "The modified-buffer star is mocking us."
     "I could eat a whole .spacemacs.")
    (starving
     "...I'm eating your undo history next."
     "SAVE. SOMETHING. ANYTHING."
     "No cursed energy left. No faith either.")
    (sad
     "Do you even hjkl?"
     "I'm not sulking. I'm buffering."
     "A curse needs love. And saves.")
    (sulking
     "You used the arrow keys. I saw it."
     "hjkl. We talked about this."
     "The arrow keys broke our binding vow."
     "Arrow keys? In THIS economy?")
    (gojo
     "Throughout heaven and earth, I alone :w."
     "Relax. I'm the strongest."
     "Infinity is just a buffer that never fills."
     "The Six Eyes see your unsaved buffers."
     "hjkl because I'm the strongest. Obviously."))
  "Things the pet says, by mood (or `gojo' for the final form).")

(defconst cursed-gotchi--arrow-complaints
  '("%s saw you press <%s>.  (¬_¬)"
    "%s: hjkl.  H J K L."
    "%s felt that <%s> in its cursed soul."
    "%s is drafting a binding vow against <%s>.")
  "Echo-area complaints for arrow keys; args are name and key.")

;;;; State

(defvar cursed-gotchi--state nil
  "The pet, as a plist.  Saved to `cursed-gotchi-state-file'.")

(defvar cursed-gotchi--tick-timer nil)
(defvar cursed-gotchi--anim-timer nil)
(defvar cursed-gotchi--ticks 0)
(defvar cursed-gotchi--frame 0)
(defvar cursed-gotchi--last-sulk-message 0)
(defvar cursed-gotchi--event-line nil
  "(TEXT . EXPIRES) shown instead of the idle line until EXPIRES.")
(defvar cursed-gotchi--idle-line nil
  "(TEXT . EXPIRES) the current idle chatter.")
(defvar cursed-gotchi--reaction nil
  "(KIND FRAMES-LEFT . DATA) a short animation: play, flinch or heart.")
(defvar cursed-gotchi--expansion 0
  "Frames of domain-expansion animation left to show.")
(defvar cursed-gotchi--expansion-into nil
  "Stage name the current domain expansion reveals.")
(defvar cursed-gotchi--banner nil
  "(TEXT . FRAMES-LEFT) a header banner, e.g. for level-ups.")
(defvar cursed-gotchi--preview nil
  "When non-nil, a stage symbol the window shows instead of the real one.")
(defvar cursed-gotchi--mode-line-string nil)
(put 'cursed-gotchi--mode-line-string 'risky-local-variable t)

(defconst cursed-gotchi--buffer-name "*cursed-gotchi*")

(defconst cursed-gotchi--dir
  (file-name-directory (or load-file-name buffer-file-name default-directory))
  "Where this file (and ai_backends.py) lives.")

(defvar cursed-gotchi--last-save (float-time)
  "When the user last saved a file in this session.")
(defvar cursed-gotchi--duck-chat nil
  "The rubber-duck conversation in progress, a plist, or nil.")
(defvar cursed-gotchi--duck-line nil
  "What the duck last said, shown in the pet window.")
(defvar cursed-gotchi--duck-last-nudge 0)
(defvar cursed-gotchi--duck-command-function #'cursed-gotchi--duck-command
  "Function of SERVER returning the command that asks it (tests swap it).")

(defun cursed-gotchi--new-state (&optional now)
  "A freshly hatched pet, born at NOW."
  (let ((now (or now (float-time))))
    (list :version 1 :name cursed-gotchi-default-name :born now
          :last-tick now :xp 0 :level 1 :hunger 80.0 :mood 70.0
          :meals 0 :snacks 0 :betrayals 0 :hjkl 0
          :last-meal 0 :last-pet 0 :last-betrayal 0 :duck nil)))

(defsubst cursed-gotchi--get (key)
  (plist-get cursed-gotchi--state key))

(defun cursed-gotchi--set (key value)
  (setq cursed-gotchi--state (plist-put cursed-gotchi--state key value))
  value)

(defun cursed-gotchi--clamp (x)
  (min 100.0 (max 0.0 (float x))))

(defun cursed-gotchi--read-state-file ()
  "Read the saved state, or nil if there is none or it is unreadable."
  (when (file-readable-p cursed-gotchi-state-file)
    (condition-case err
        (with-temp-buffer
          (insert-file-contents cursed-gotchi-state-file)
          (let ((s (read (current-buffer))))
            (and (consp s) (keywordp (car s)) (plist-get s :version) s)))
      (error (message "cursed-gotchi: could not read %s: %s"
                      cursed-gotchi-state-file (error-message-string err))
             nil))))

(defun cursed-gotchi--load (&optional now)
  "Load the pet from disk (or hatch one) and let it catch up on lost time."
  (setq cursed-gotchi--state (or (cursed-gotchi--read-state-file)
                                 (cursed-gotchi--new-state now)))
  ;; Fill in keys added by later versions.
  (cl-loop for (k v) on (cursed-gotchi--new-state now) by #'cddr
           unless (plist-member cursed-gotchi--state k)
           do (cursed-gotchi--set k v))
  (cursed-gotchi--sleep-until (or now (float-time)))
  cursed-gotchi--state)

(defun cursed-gotchi--ensure-state ()
  (unless cursed-gotchi--state (cursed-gotchi--load)))

(defun cursed-gotchi--save ()
  "Write the pet to `cursed-gotchi-state-file'."
  (when cursed-gotchi--state
    (condition-case err
        (let ((dir (file-name-directory cursed-gotchi-state-file))
              (print-length nil)
              (print-level nil)
              (coding-system-for-write 'utf-8-unix))
          (unless (file-directory-p dir) (make-directory dir t))
          (with-temp-file cursed-gotchi-state-file
            (insert ";; cursed-gotchi save file  -*- mode: lisp-data -*-\n")
            (prin1 cursed-gotchi--state (current-buffer))
            (insert "\n")))
      (error (message "cursed-gotchi: could not save: %s"
                      (error-message-string err))))))

;;;; Rules

(defun cursed-gotchi--xp-for-level (level)
  (* cursed-gotchi-xp-curve (expt (1- level) 2)))

(defun cursed-gotchi--level-for-xp (xp)
  (let ((level 1))
    (while (and (< level 10) (>= xp (cursed-gotchi--xp-for-level (1+ level))))
      (cl-incf level))
    level))

(defun cursed-gotchi--stage (level)
  "The (SPRITE MIN-LEVEL NAME) entry for LEVEL."
  (car (last (cl-remove-if (lambda (s) (> (nth 1 s) level))
                           cursed-gotchi--stages))))

(defun cursed-gotchi--grade (level)
  (aref cursed-gotchi--grades (1- (max 1 (min 10 level)))))

(defun cursed-gotchi--mood-state (&optional now)
  "One of the keys of `cursed-gotchi--moods'."
  (let ((now (or now (float-time)))
        (hunger (cursed-gotchi--get :hunger))
        (mood (cursed-gotchi--get :mood)))
    (cond ((<= hunger 0) 'starving)
          ((< (- now (cursed-gotchi--get :last-betrayal)) 30) 'sulking)
          ((< hunger 25) 'hungry)
          ((< mood 30) 'sad)
          ((>= mood 70) 'happy)
          (t 'content))))

(defun cursed-gotchi--sleep-until (now)
  "Apply time spent asleep (Emacs closed or the machine suspended)."
  (let ((hours (/ (max 0 (- now (cursed-gotchi--get :last-tick))) 3600.0)))
    (cursed-gotchi--set :hunger
                        (cursed-gotchi--clamp
                         (- (cursed-gotchi--get :hunger)
                            (* 0.5 hours cursed-gotchi-hunger-per-hour))))
    (cursed-gotchi--set :last-tick now)))

(defun cursed-gotchi--tick (&optional now)
  "Advance hunger and mood to NOW.  Run every minute by the mode's timer."
  (when cursed-gotchi--state
    (let* ((now (or now (float-time)))
           (elapsed (max 0 (- now (cursed-gotchi--get :last-tick))))
           (old-hunger (cursed-gotchi--get :hunger)))
      (if (> elapsed 600)
          ;; A gap this long means the machine slept; so did the pet.
          (cursed-gotchi--sleep-until now)
        (let* ((minutes (/ elapsed 60.0))
               (hunger (cursed-gotchi--clamp
                        (- old-hunger
                           (* (/ minutes 60.0) cursed-gotchi-hunger-per-hour))))
               (mood (cursed-gotchi--get :mood)))
          (setq mood (cond ((<= hunger 0) (- mood (* 3 minutes)))
                           ((< hunger 25) (- mood (* 1.5 minutes)))
                           ((and (>= hunger 50) (< mood 80))
                            (min 80 (+ mood minutes)))
                           (t mood)))
          (cursed-gotchi--set :hunger hunger)
          (cursed-gotchi--set :mood (cursed-gotchi--clamp mood))
          (cursed-gotchi--set :last-tick now)))
      (let ((hunger (cursed-gotchi--get :hunger)))
        (cond ((and (<= hunger 0) (> old-hunger 0))
               (cursed-gotchi--chat "%s is starving! Save something!"
                                    (cursed-gotchi--get :name)))
              ((and (< hunger 30) (>= old-hunger 30))
               (cursed-gotchi--chat "%s is hungry.  Save a file to feed it."
                                    (cursed-gotchi--get :name)))))
      (cursed-gotchi--duck-maybe-nudge now)
      (when (zerop (% (cl-incf cursed-gotchi--ticks) 5))
        (cursed-gotchi--save))
      (cursed-gotchi--refresh))))

(defun cursed-gotchi--feed (&optional now food)
  "Feed the pet at NOW.  FOOD is the name of what was saved."
  (cursed-gotchi--ensure-state)
  (let* ((now (or now (float-time)))
         (hunger (cursed-gotchi--get :hunger))
         (food (or food "something")))
    (if (< (- now (cursed-gotchi--get :last-meal)) cursed-gotchi-meal-cooldown)
        (progn
          (cursed-gotchi--set :hunger (cursed-gotchi--clamp (+ hunger 2)))
          (cursed-gotchi--set :snacks (1+ (cursed-gotchi--get :snacks)))
          (cursed-gotchi--event (format "*nibbles %s* (snack)" food)))
      (let* ((mood (cursed-gotchi--get :mood))
             (mult (cond ((>= mood 70) 1.5) ((< mood 30) 0.5) (t 1.0)))
             (xp (round (* cursed-gotchi-meal-xp mult))))
        (cursed-gotchi--set :hunger (cursed-gotchi--clamp
                                     (+ hunger cursed-gotchi-meal-size)))
        (cursed-gotchi--set :mood (cursed-gotchi--clamp (+ mood 3)))
        (cursed-gotchi--set :last-meal now)
        (cursed-gotchi--set :meals (1+ (cursed-gotchi--get :meals)))
        (cursed-gotchi--event
         (if (>= hunger 95)
             (format "So full... (+%d xp anyway)" xp)
           (format "*munch* %s. +%d xp" food xp)))
        (cursed-gotchi--gain-xp xp)
        (cursed-gotchi--save)))
    (cursed-gotchi--refresh)))

(defun cursed-gotchi--gain-xp (n)
  (let ((old (cursed-gotchi--level-for-xp (cursed-gotchi--get :xp))))
    (cursed-gotchi--set :xp (+ (cursed-gotchi--get :xp) n))
    (let ((new (cursed-gotchi--level-for-xp (cursed-gotchi--get :xp))))
      (cursed-gotchi--set :level new)
      (when (> new old)
        (cursed-gotchi--level-up old new)))))

(defun cursed-gotchi--level-up (old new)
  (let ((name (cursed-gotchi--get :name))
        (from (cursed-gotchi--stage old))
        (to (cursed-gotchi--stage new)))
    (if (eq (car from) (car to))
        (progn
          (setq cursed-gotchi--banner
                (cons (format "LEVEL UP  Lv %d · %s" new (cursed-gotchi--grade new))
                      8))
          (cursed-gotchi--chat "%s reached Lv %d (%s)."
                               name new (cursed-gotchi--grade new)))
      (cursed-gotchi--domain-expansion (nth 2 to))
      (cursed-gotchi--chat "DOMAIN EXPANSION!  %s evolved into %s!"
                           name (nth 2 to))
      (when cursed-gotchi-popup-on-evolve
        (cursed-gotchi--display nil)))))

(defun cursed-gotchi--domain-expansion (into)
  (setq cursed-gotchi--expansion 12
        cursed-gotchi--expansion-into into)
  (cursed-gotchi--start-animation))

(defun cursed-gotchi--betrayed (key &optional now)
  "The user pressed arrow KEY."
  (let ((now (or now (float-time))))
    (cursed-gotchi--set :betrayals (1+ (cursed-gotchi--get :betrayals)))
    (cursed-gotchi--set :mood (cursed-gotchi--clamp
                               (- (cursed-gotchi--get :mood)
                                  cursed-gotchi-arrow-penalty)))
    (cursed-gotchi--set :last-betrayal now)
    (setq cursed-gotchi--idle-line nil)
    (when (> (- now cursed-gotchi--last-sulk-message) 4)
      (setq cursed-gotchi--last-sulk-message now)
      (cursed-gotchi--chat
       (seq-random-elt cursed-gotchi--arrow-complaints)
       (cursed-gotchi--get :name) key))
    (cursed-gotchi--update-mode-line)))

(defconst cursed-gotchi--hjkl-commands
  '(evil-backward-char evil-forward-char evil-next-line evil-previous-line
    evil-next-visual-line evil-previous-visual-line)
  "Motions that make the pet a little happier when typed as hjkl.")

(defun cursed-gotchi--pre-command ()
  "Watch for arrow keys (sad) and hjkl motions (slightly happy)."
  (when cursed-gotchi--state
    (condition-case nil
        (let ((ev last-command-event))
          (cond
           ((and ev (symbolp ev)
                 (memq (event-basic-type ev) '(up down left right)))
            (unless (or (minibufferp)
                        (apply #'derived-mode-p
                               cursed-gotchi-arrow-exempt-modes))
              (cursed-gotchi--betrayed (symbol-name ev))))
           ((and (memq ev '(?h ?j ?k ?l))
                 (memq this-command cursed-gotchi--hjkl-commands))
            (cursed-gotchi--set :hjkl (1+ (cursed-gotchi--get :hjkl)))
            (cursed-gotchi--set :mood (cursed-gotchi--clamp
                                       (+ (cursed-gotchi--get :mood) 0.02))))))
      (error nil))))

(defun cursed-gotchi--after-save ()
  "Feed the pet, but only for saves the user made.
Timer-driven saves (e.g. `auto-save-visited-mode') run outside any
command, where `this-command' is nil."
  (when (and cursed-gotchi--state this-command)
    (setq cursed-gotchi--last-save (float-time))
    (cursed-gotchi--feed nil (and buffer-file-name
                                  (file-name-nondirectory buffer-file-name)))))

;;;; Talking

(defun cursed-gotchi--chat (fmt &rest args)
  "Message FMT with ARGS when `cursed-gotchi-chatty'."
  (when cursed-gotchi-chatty
    (let ((message-log-max nil))
      (apply #'message (concat "👹 " fmt) args))))

(defun cursed-gotchi--event (text &optional seconds)
  "Show TEXT in the pet window for SECONDS (default 6)."
  (setq cursed-gotchi--event-line (cons text (+ (float-time) (or seconds 6)))))

(defun cursed-gotchi--speech (stage mood)
  "The line the pet is saying right now."
  (let ((now (float-time)))
    (cond
     ((and cursed-gotchi--event-line (< now (cdr cursed-gotchi--event-line)))
      (car cursed-gotchi--event-line))
     ((and cursed-gotchi--idle-line (< now (cdr cursed-gotchi--idle-line)))
      (car cursed-gotchi--idle-line))
     (t
      (let* ((key (if (and (eq stage 'gojo) (memq mood '(happy content)))
                      'gojo
                    mood))
             (text (seq-random-elt (alist-get key cursed-gotchi--lines))))
        (setq cursed-gotchi--idle-line (cons text (+ now 25)))
        text)))))

;;;; Mode line

(defun cursed-gotchi--bar-text (value cells)
  (let ((n (round (* cells (/ (cursed-gotchi--clamp value) 100.0)))))
    (concat (make-string n ?■) (make-string (- cells n) ?□))))

(defun cursed-gotchi--update-mode-line ()
  (setq cursed-gotchi--mode-line-string
        (when cursed-gotchi--state
          (let* ((mood (cursed-gotchi--mood-state))
                 (spec (alist-get mood cursed-gotchi--moods))
                 (level (cursed-gotchi--get :level))
                 (hunger (cursed-gotchi--get :hunger)))
            (concat
             " "
             (propertize
              (format "%s Lv%d %s" (car spec) level
                      (cursed-gotchi--bar-text hunger 5))
              'face `(:foreground ,(if (eq mood 'happy) "#c4b5fd" (cadr spec))
                                  :weight bold)
              'help-echo (format "%s · %s · Lv %d\nHunger %d%%  Mood %d%%\nmouse-1: open"
                                 (cursed-gotchi--get :name)
                                 (nth 2 (cursed-gotchi--stage level))
                                 level (round hunger)
                                 (round (cursed-gotchi--get :mood)))
              'mouse-face 'mode-line-highlight
              'local-map (make-mode-line-mouse-map 'mouse-1 #'cursed-gotchi))
             " "))))
  (force-mode-line-update t))

;;;; Drawing

(defun cursed-gotchi--sprite (stage frame mood)
  "Rows of pixel codes for STAGE at animation FRAME in MOOD."
  (let* ((blink (and (not (eq mood 'sulking)) (= (% frame 9) 6)))
         (peek (and (eq stage 'gojo) (memq (% frame 14) '(8 9 10))))
         (rows (alist-get (if peek 'gojo-peek stage) cursed-gotchi--sprites)))
    (cond (blink
           (mapcar (lambda (r) (replace-regexp-in-string "[Ek]" "D" r t t)) rows))
          ((eq mood 'sulking)
           ;; Eyes narrowed: the top row of each eye shuts.
           (let ((seen nil))
             (mapcar (lambda (r)
                       (if (and (not seen) (string-match-p "E" r))
                           (progn (setq seen t)
                                  (replace-regexp-in-string "[Ek]" "D" r t t))
                         r))
                     rows)))
          (t rows))))

(defun cursed-gotchi--pixel (color)
  (propertize "  " 'face (list :background color)))

(defun cursed-gotchi--sparkle (color)
  (propertize (concat (seq-random-elt '("·" "+" "*" "°" "·"))
                      " ")
              'face (list :foreground color)))

(defun cursed-gotchi--draw-sprite (rows eye-color aura-color density dx dy)
  "Insert ROWS as pixels with a 2-pixel aura margin, offset by DX, DY."
  (let* ((w (length (car rows)))
         (h (length rows))
         (margin 2)
         (total-w (+ w (* 2 margin)))
         (total-h (+ h (* 2 margin)))
         (pad (max 0 (/ (- (window-body-width
                             (or (get-buffer-window (current-buffer) t)
                                 (selected-window)))
                            (* 2 total-w))
                         2)))
         (pad-str (make-string pad ?\s)))
    (dotimes (y total-h)
      (insert pad-str)
      (dotimes (x total-w)
        (let* ((sx (- x margin dx))
               (sy (- y margin dy))
               (code (and (>= sx 0) (< sx w) (>= sy 0) (< sy h)
                          (aref (nth sy rows) sx)))
               (color (cond ((null code) nil)
                            ((eq code ?E) eye-color)
                            (t (alist-get code cursed-gotchi--palette)))))
          (insert (cond (color (cursed-gotchi--pixel color))
                        ((< (random 1000) density) (cursed-gotchi--sparkle aura-color))
                        (t "  ")))))
      (insert "\n"))))

(defun cursed-gotchi--bar (label value cells color &optional suffix)
  (insert (format "  %-7s" label))
  (let ((n (round (* cells (/ (cursed-gotchi--clamp value) 100.0)))))
    (insert (propertize (make-string n ?\s) 'face (list :background color)))
    (insert (propertize (make-string (- cells n) ?\s)
                        'face '(:background "#2a2438"))))
  (insert " " (or suffix (format "%3d%%" (round value))) "\n"))

(defun cursed-gotchi--age (seconds)
  (let* ((s (max 0 (floor seconds)))
         (d (/ s 86400)) (h (/ (% s 86400) 3600)) (m (/ (% s 3600) 60)))
    (cond ((> d 0) (format "%dd %dh" d h))
          ((> h 0) (format "%dh %dm" h m))
          (t (format "%dm" m)))))

(defun cursed-gotchi--centered (text face width)
  (let ((pad (max 0 (/ (- width (string-width text)) 2))))
    (concat (make-string pad ?\s) (propertize text 'face face))))

(defun cursed-gotchi--draw-expansion (width)
  "One frame of the domain-expansion starfield."
  (let* ((height 26)
         (mid (/ height 2))
         (into cursed-gotchi--expansion-into))
    (dotimes (y height)
      (cond
       ((= y (- mid 2))
        (insert (cursed-gotchi--centered "領 域 展 開" '(:foreground "#e0f2fe" :weight bold :height 1.3) width)))
       ((= y mid)
        (insert (cursed-gotchi--centered "D O M A I N   E X P A N S I O N"
                                         '(:foreground "#38bdf8" :weight bold) width)))
       ((and (= y (+ mid 2)) (< cursed-gotchi--expansion 6))
        (insert (cursed-gotchi--centered (format "→ %s" into)
                                         '(:foreground "#c4b5fd" :weight bold) width)))
       (t
        (dotimes (_ width)
          (insert (if (< (random 100) 7)
                      (propertize (seq-random-elt '("·" "*" "+" "." "°"))
                                  'face (list :foreground
                                              (seq-random-elt '("#ffffff" "#bae6fd" "#38bdf8" "#a78bfa"))))
                    " ")))))
      (insert "\n"))))

(defun cursed-gotchi--render ()
  "Redraw the pet window."
  (when-let* ((buf (get-buffer cursed-gotchi--buffer-name)))
    (with-current-buffer buf
      (let* ((inhibit-read-only t)
             (win (get-buffer-window buf t))
             (width (if win (window-body-width win) cursed-gotchi-window-width))
             (frame cursed-gotchi--frame)
             (level (cursed-gotchi--get :level))
             (stage-entry (if cursed-gotchi--preview
                              (assq cursed-gotchi--preview cursed-gotchi--stages)
                            (cursed-gotchi--stage level)))
             (stage (car stage-entry))
             (mood (cursed-gotchi--mood-state))
             (spec (alist-get mood cursed-gotchi--moods))
             (reaction (car cursed-gotchi--reaction))
             (hunger (cursed-gotchi--get :hunger))
             (xp (cursed-gotchi--get :xp)))
        (erase-buffer)
        (if (> cursed-gotchi--expansion 0)
            (cursed-gotchi--draw-expansion width)
          ;; Header
          (insert "\n  "
                  (propertize (cursed-gotchi--get :name)
                              'face '(:foreground "#c4b5fd" :weight bold :height 1.2))
                  (propertize (format "  %s" (nth 2 stage-entry))
                              'face '(:foreground "#a78bfa"))
                  (if cursed-gotchi--preview
                      (propertize "  (preview)" 'face '(:foreground "#fbbf24"))
                    "")
                  "\n  "
                  (propertize (format "Lv %d · %s" level (cursed-gotchi--grade level))
                              'face '(:foreground "#8b8ba7"))
                  "\n")
          (insert (if cursed-gotchi--banner
                      (cursed-gotchi--centered (car cursed-gotchi--banner)
                                               '(:foreground "#fbbf24" :weight bold)
                                               width)
                    "")
                  "\n")
          ;; Sprite
          (let* ((bob (if (and (memq mood '(happy content)) (>= (% frame 4) 2)) 1 0))
                 (dx (pcase reaction
                       ('play (pcase (cddr cursed-gotchi--reaction)
                                (?h -1) (?l 1) (_ 0)))
                       ((guard (eq mood 'starving)) (if (cl-oddp frame) 1 0))
                       ('flinch (if (cl-oddp frame) 1 -1))
                       (_ 0)))
                 (dy (pcase reaction
                       ('play (pcase (cddr cursed-gotchi--reaction)
                                (?k -1) (?j 1) (_ 0)))
                       (_ (- bob))))
                 (gojo (eq stage 'gojo))
                 (aura (cond ((eq reaction 'heart) "#f472b6")
                             ((eq mood 'starving) "#ef4444")
                             (gojo "#7dd3fc")
                             (t "#c084fc")))
                 (density (cond ((eq reaction 'heart) 120)
                                ((memq mood '(sad starving sulking)) 15)
                                (gojo 60)
                                (t 35))))
            (cursed-gotchi--draw-sprite (cursed-gotchi--sprite stage frame mood)
                                        (cadr spec) aura density dx dy))
          ;; Speech
          (insert "\n  "
                  (propertize (format "%s  " (car spec)) 'face '(:foreground "#c4b5fd"))
                  (propertize (format "“%s”" (cursed-gotchi--speech stage mood))
                              'face '(:slant italic))
                  "\n\n")
          (when cursed-gotchi--duck-line
            (cursed-gotchi--draw-duck-line width))
          ;; Stats
          (let* ((next (cursed-gotchi--xp-for-level (min 10 (1+ level))))
                 (prev (cursed-gotchi--xp-for-level level))
                 (pct (if (>= level 10) 100
                        (* 100.0 (/ (float (- xp prev)) (max 1 (- next prev)))))))
            (cursed-gotchi--bar "hunger" hunger 22
                                (if (< hunger 25) "#ef4444" "#8b5cf6"))
            (cursed-gotchi--bar "mood" (cursed-gotchi--get :mood) 22
                                (if (< (cursed-gotchi--get :mood) 30) "#93c5fd" "#f472b6"))
            (cursed-gotchi--bar "xp" pct 22 "#fbbf24"
                                (if (>= level 10) (format "%d MAX" xp)
                                  (format "%d/%d" xp next))))
          (insert (propertize
                   (format "\n  meals %d · snacks %d · age %s\n  hjkl %d · arrow-key betrayals %d\n"
                           (cursed-gotchi--get :meals) (cursed-gotchi--get :snacks)
                           (cursed-gotchi--age (- (float-time) (cursed-gotchi--get :born)))
                           (cursed-gotchi--get :hjkl) (cursed-gotchi--get :betrayals))
                   'face '(:foreground "#8b8ba7")))
          (insert (propertize
                   (format "\n  p pet · t talk · hjkl play · r rename · v preview · q hide\n  D duck mode: %s\n"
                           (if (cursed-gotchi--get :duck) "on" "off"))
                   'face '(:foreground "#5b5675"))))
        (goto-char (point-max))
        (when win
          (set-window-start win (point-min) t)
          (set-window-point win (point-max)))))))

(defun cursed-gotchi--advance ()
  "Step all short-lived animations by one frame."
  (cl-incf cursed-gotchi--frame)
  (when (> cursed-gotchi--expansion 0)
    (cl-decf cursed-gotchi--expansion))
  (when cursed-gotchi--banner
    (if (> (cdr cursed-gotchi--banner) 1)
        (setcdr cursed-gotchi--banner (1- (cdr cursed-gotchi--banner)))
      (setq cursed-gotchi--banner nil)))
  (when cursed-gotchi--reaction
    (if (> (cadr cursed-gotchi--reaction) 1)
        (setcar (cdr cursed-gotchi--reaction) (1- (cadr cursed-gotchi--reaction)))
      (setq cursed-gotchi--reaction nil))))

(defun cursed-gotchi--animate ()
  (condition-case err
      (let ((buf (get-buffer cursed-gotchi--buffer-name)))
        (cond ((not (buffer-live-p buf)) (cursed-gotchi--stop-animation))
              ((get-buffer-window buf t)
               (cursed-gotchi--advance)
               (cursed-gotchi--render))))
    (error (message "cursed-gotchi: %s" (error-message-string err)))))

(defun cursed-gotchi--start-animation ()
  (unless (timerp cursed-gotchi--anim-timer)
    (setq cursed-gotchi--anim-timer
          (run-with-timer 0 cursed-gotchi-frame-interval #'cursed-gotchi--animate))))

(defun cursed-gotchi--stop-animation ()
  (when (timerp cursed-gotchi--anim-timer)
    (cancel-timer cursed-gotchi--anim-timer))
  (setq cursed-gotchi--anim-timer nil))

(defun cursed-gotchi--refresh ()
  "Update the mode line, and the pet window if it is showing."
  (cursed-gotchi--update-mode-line)
  (when-let* ((buf (get-buffer cursed-gotchi--buffer-name)))
    (when (get-buffer-window buf t)
      (cursed-gotchi--render))))

;;;; The pet window

(defvar cursed-gotchi-view-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map "p" #'cursed-gotchi-pet)
    (define-key map "r" #'cursed-gotchi-rename)
    (define-key map "v" #'cursed-gotchi-preview)
    (define-key map "d" #'cursed-gotchi-domain-expansion)
    (define-key map "t" #'cursed-gotchi-duck-talk)
    (define-key map "D" #'cursed-gotchi-duck-toggle)
    (define-key map "q" #'quit-window)
    (define-key map "?" #'describe-mode)
    (dolist (k '("h" "j" "k" "l"))
      (define-key map k #'cursed-gotchi-play))
    (dolist (k '([up] [down] [left] [right]))
      (define-key map k #'cursed-gotchi-flinch))
    map)
  "Keys for the pet window.")

(define-derived-mode cursed-gotchi-view-mode special-mode "Cursed-Gotchi"
  "Your cursed spirit.  Save files to feed it; use hjkl, not arrows.

\\{cursed-gotchi-view-mode-map}"
  (setq-local buffer-undo-list t)
  (setq-local truncate-lines t)
  (setq-local line-spacing 0)
  (setq-local show-trailing-whitespace nil)
  (setq-local cursor-type nil)
  (setq-local evil-emacs-state-cursor '(nil))
  ;; hl-line would paint over a row of pixels.
  (setq-local global-hl-line-mode nil)
  (when (fboundp 'hl-line-mode) (hl-line-mode -1))
  (add-hook 'kill-buffer-hook #'cursed-gotchi--stop-animation nil t))

(with-eval-after-load 'evil
  (evil-set-initial-state 'cursed-gotchi-view-mode 'emacs))

(defun cursed-gotchi--display (select)
  "Show the pet window; SELECT it when non-nil."
  (cursed-gotchi--ensure-state)
  (let ((buf (get-buffer-create cursed-gotchi--buffer-name)))
    (with-current-buffer buf
      (unless (derived-mode-p 'cursed-gotchi-view-mode)
        (cursed-gotchi-view-mode)))
    (let ((win (display-buffer
                buf `(display-buffer-in-side-window
                      (side . right) (slot . 0)
                      (window-width . ,cursed-gotchi-window-width)
                      (preserve-size . (t . nil))))))
      (when (and select win) (select-window win)))
    (cursed-gotchi--render)
    (cursed-gotchi--start-animation)
    buf))

;;;; Rubber duck

(defconst cursed-gotchi--duck-servers '("claude" "copilot" "personalserver"))

(defconst cursed-gotchi--duck-offline-questions
  '("What did you expect %s to do, in one sentence?"
    "What does %s actually do instead?"
    "Which line in %s is the first one you're not sure about?"
    "What's the smallest input that makes %s go wrong?"
    "What changed since %s last worked?"
    "Explain %s to me line by line. Where do you hesitate?"
    "What does the caller of %s assume that might not be true?"
    "If %s were correct, what else would have to be true?")
  "Questions the duck asks when nothing is sent anywhere.")

(defun cursed-gotchi--duck-system-prompt ()
  (format "You are %s, a small cursed-spirit pet acting as a rubber duck for a \
programmer who is stuck. Ask exactly ONE short question (under 30 words) that \
helps them find the problem in their code themselves. Never give the answer, \
never write or fix code, never explain at length. Plain text, no Markdown."
          (cursed-gotchi--get :name)))

(defun cursed-gotchi--duck-command (server)
  (list cursed-gotchi-duck-python
        (expand-file-name "ai_backends.py" cursed-gotchi--dir)
        server))

(defun cursed-gotchi--duck-source-buffer ()
  "The code buffer to talk about (not the pet window itself)."
  (let ((buf (current-buffer)))
    (if (not (derived-mode-p 'cursed-gotchi-view-mode))
        buf
      (let ((win (get-mru-window nil nil t)))
        (if (and win (not (eq (window-buffer win) buf)))
            (window-buffer win)
          (other-buffer buf t))))))

(defun cursed-gotchi--duck-label ()
  "Name of the function at point, or the line number."
  (let ((name (or (ignore-errors (require 'which-func) (which-function))
                  (ignore-errors (add-log-current-defun)))))
    (if (and name (not (string-empty-p name)))
        (format "`%s'" name)
      (format "line %d" (line-number-at-pos)))))

(defun cursed-gotchi--duck-code (buf)
  "Plist describing the code at point in BUF: :label :file :mode :code :lines."
  (with-current-buffer buf
    (save-excursion
      (let ((pt (point)) beg end)
        (ignore-errors
          (let ((e (progn (end-of-defun) (point)))
                (b (progn (beginning-of-defun) (point))))
            (when (and (<= b pt) (<= pt e) (< b e))
              (setq beg b end e))))
        (goto-char pt)
        (when (or (null beg) (> (count-lines beg end) 150))
          (setq beg (line-beginning-position -29)
                end (line-end-position 31)))
        (list :label (cursed-gotchi--duck-label)
              :file (buffer-name)
              :dir default-directory
              :mode (symbol-name major-mode)
              :code (buffer-substring-no-properties beg end)
              :lines (count-lines beg end))))))

(defun cursed-gotchi--duck-say (text)
  "Show TEXT as the duck's line in the pet window."
  (setq cursed-gotchi--duck-line text)
  (cursed-gotchi--refresh))

(defun cursed-gotchi--wrap (text width)
  "TEXT broken into lines of at most WIDTH columns."
  (let ((lines nil) (line ""))
    (dolist (word (split-string text "[ \t\n]+" t))
      (if (and (> (length line) 0) (> (+ (length line) 1 (length word)) width))
          (progn (push line lines) (setq line word))
        (setq line (if (string-empty-p line) word (concat line " " word)))))
    (unless (string-empty-p line) (push line lines))
    (nreverse lines)))

(defun cursed-gotchi--draw-duck-line (width)
  (let ((chat cursed-gotchi--duck-chat))
    (insert "  " (propertize
                  (cond ((null chat) "rubber duck")
                        ((plist-get chat :offline) "rubber duck · offline, nothing sent")
                        (t (format "rubber duck · %s" (plist-get chat :server))))
                  'face '(:foreground "#fbbf24" :weight bold))
            "\n")
    (dolist (line (cursed-gotchi--wrap cursed-gotchi--duck-line (max 20 (- width 6))))
      (insert "  " (propertize "│ " 'face '(:foreground "#fbbf24")) line "\n"))
    (insert "\n")))

(defun cursed-gotchi--duck-maybe-nudge (now)
  "Offer to talk when duck mode is on and the user hasn't saved in a while."
  (when (and (cursed-gotchi--get :duck)
             (not cursed-gotchi--duck-chat)
             (> (- now cursed-gotchi--last-save) cursed-gotchi-duck-after)
             (> (- now cursed-gotchi--duck-last-nudge) cursed-gotchi-duck-after))
    (let ((buf (window-buffer (selected-window)))
          (idle (current-idle-time)))
      (when (and (buffer-file-name buf) (buffer-modified-p buf)
                 (or (null idle) (< (float-time idle) 120)))
        (setq cursed-gotchi--duck-last-nudge now)
        (let ((label (with-current-buffer buf (cursed-gotchi--duck-label))))
          (cursed-gotchi--duck-say
           (format "No save in %d min. Stuck in %s? %s to talk it through."
                   (/ cursed-gotchi-duck-after 60) label cursed-gotchi-duck-key-hint))
          (cursed-gotchi--chat "%s: stuck in %s?  %s to talk it through."
                               (cursed-gotchi--get :name) label cursed-gotchi-duck-key-hint)
          (cursed-gotchi--display nil))))))

(defun cursed-gotchi--duck-offline-question ()
  (let* ((chat cursed-gotchi--duck-chat)
         (n (plist-get chat :asked))
         (qs cursed-gotchi--duck-offline-questions))
    (setq cursed-gotchi--duck-chat (plist-put chat :asked (1+ n)))
    (format (nth (% n (length qs)) qs) (plist-get chat :label))))

(defun cursed-gotchi--duck-send ()
  "Ask the chosen server for the duck's next question (asynchronously)."
  (let* ((chat cursed-gotchi--duck-chat)
         (server (plist-get chat :server))
         (request (json-encode
                   `((system . ,(cursed-gotchi--duck-system-prompt))
                     (messages . ,(vconcat
                                   (mapcar (lambda (m) `((role . ,(car m))
                                                         (content . ,(cdr m))))
                                           (plist-get chat :messages))))
                     (effort . ,cursed-gotchi-duck-effort))))
         (out (generate-new-buffer " *cursed-gotchi-duck*"))
         (err (generate-new-buffer " *cursed-gotchi-duck-err*"))
         (default-directory (let ((d (plist-get chat :dir)))
                              (if (and d (file-directory-p d) (not (file-remote-p d)))
                                  d
                                (expand-file-name "~/"))))
         (proc (make-process
                :name "cursed-gotchi-duck"
                :buffer out
                :stderr err
                :command (funcall cursed-gotchi--duck-command-function server)
                :connection-type 'pipe
                :noquery t
                :sentinel
                (lambda (p _event)
                  (when (memq (process-status p) '(exit signal))
                    ;; Give the stderr pipe a moment to drain.
                    (run-at-time 0.1 nil #'cursed-gotchi--duck-finished p out err))))))
    (setq cursed-gotchi--duck-chat (plist-put chat :proc proc))
    (process-send-string proc request)
    (process-send-eof proc)
    (cursed-gotchi--duck-say (format "%s is thinking (%s)…"
                                     (cursed-gotchi--get :name) server))))

(defun cursed-gotchi--duck-finished (proc out err)
  (let ((ok (and (eq (process-status proc) 'exit) (zerop (process-exit-status proc))))
        (reply (with-current-buffer out (string-trim (buffer-string))))
        (problem (with-current-buffer err (string-trim (buffer-string)))))
    (kill-buffer out)
    (kill-buffer err)
    (let ((chat cursed-gotchi--duck-chat))
      (when (and chat (eq (plist-get chat :proc) proc))
        (setq cursed-gotchi--duck-chat (plist-put chat :proc nil))
        (if (and ok (not (string-empty-p reply)))
            (progn
              (setq cursed-gotchi--duck-chat
                    (plist-put cursed-gotchi--duck-chat :messages
                               (append (plist-get chat :messages)
                                       (list (cons "assistant" reply)))))
              (cursed-gotchi--duck-question reply))
          (let ((why (if (string-empty-p problem) "no answer" problem)))
            (setq cursed-gotchi--duck-chat nil)
            (cursed-gotchi--duck-say (format "Couldn't reach %s: %s"
                                             (plist-get chat :server) why))
            (message "cursed-gotchi duck: %s failed: %s" (plist-get chat :server) why)))))))

(defun cursed-gotchi--duck-question (question)
  "Show QUESTION and, unless the user is busy in the minibuffer, ask for a reply."
  (cursed-gotchi--duck-say question)
  (cursed-gotchi--set :mood (cursed-gotchi--clamp (+ (cursed-gotchi--get :mood) 2)))
  (cursed-gotchi--display nil)
  (if (active-minibuffer-window)
      (message "%s asked you something.  %s to answer."
               (cursed-gotchi--get :name) cursed-gotchi-duck-key-hint)
    (run-at-time 0 nil #'cursed-gotchi--duck-read-reply)))

(defun cursed-gotchi--duck-read-reply ()
  "Read the user's answer to the duck's last question and continue."
  (let ((chat cursed-gotchi--duck-chat))
    (when (and chat (not (plist-get chat :proc)))
      (let ((answer (string-trim
                     (read-string (format "%s: %s\nYou (RET alone ends the chat): "
                                          (cursed-gotchi--get :name)
                                          cursed-gotchi--duck-line)))))
        (cond
         ((string-empty-p answer)
          (cursed-gotchi-duck-stop)
          (cursed-gotchi--duck-say "Good luck. Save when it works (I'm hungry)."))
         ((plist-get chat :offline)
          (cursed-gotchi--duck-question (cursed-gotchi--duck-offline-question)))
         (t
          (setq cursed-gotchi--duck-chat
                (plist-put chat :messages
                           (append (plist-get chat :messages)
                                   (list (cons "user" answer)))))
          (cursed-gotchi--duck-send)))))))

(defun cursed-gotchi--duck-opening (code note)
  (format "I'm stuck in %s in %s (%s). The code:\n\n```\n%s\n```\n\nWhat's going wrong, in my words: %s"
          (plist-get code :label) (plist-get code :file) (plist-get code :mode)
          (plist-get code :code)
          (if (string-empty-p note) "(I didn't say)" note)))

(defun cursed-gotchi-duck-toggle ()
  "Turn rubber-duck mode on or off (it is off until you opt in)."
  (interactive)
  (cursed-gotchi--ensure-state)
  (cursed-gotchi--set :duck (not (cursed-gotchi--get :duck)))
  (cursed-gotchi--save)
  (unless (cursed-gotchi--get :duck) (cursed-gotchi-duck-stop))
  (message (if (cursed-gotchi--get :duck)
               "Rubber-duck mode on: %s offers to talk after %d min without saving. Nothing is sent without asking."
             "Rubber-duck mode off.%s%s")
           (if (cursed-gotchi--get :duck) (cursed-gotchi--get :name) "")
           (if (cursed-gotchi--get :duck) (/ cursed-gotchi-duck-after 60) ""))
  (cursed-gotchi--refresh))

(defun cursed-gotchi-duck-stop ()
  "End the rubber-duck chat."
  (interactive)
  (let ((proc (plist-get cursed-gotchi--duck-chat :proc)))
    (setq cursed-gotchi--duck-chat nil)
    (when (process-live-p proc) (delete-process proc))))

(defun cursed-gotchi-duck-talk ()
  "Talk through the function at point with the pet as a rubber duck.
Asks before sending anything, and which AI server to use."
  (interactive)
  (cursed-gotchi--ensure-state)
  (let ((name (cursed-gotchi--get :name)))
    (unless (cursed-gotchi--get :duck)
      (unless (y-or-n-p (format "Rubber-duck mode is off. Let %s be your rubber duck? " name))
        (user-error "Rubber-duck mode stays off"))
      (cursed-gotchi--set :duck t)
      (cursed-gotchi--save))
    (cond
     ((and cursed-gotchi--duck-chat (plist-get cursed-gotchi--duck-chat :proc))
      (message "%s is still thinking…" name))
     (cursed-gotchi--duck-chat
      (cursed-gotchi--duck-read-reply))
     (t
      (let* ((code (cursed-gotchi--duck-code (cursed-gotchi--duck-source-buffer)))
             (send (y-or-n-p (format "Send %s (%d lines of %s) to an AI server? "
                                     (plist-get code :label) (plist-get code :lines)
                                     (plist-get code :file)))))
        (setq cursed-gotchi--duck-last-nudge (float-time))
        (if (not send)
            (progn
              (setq cursed-gotchi--duck-chat
                    (list :offline t :asked 0 :label (plist-get code :label)))
              (cursed-gotchi--duck-question (cursed-gotchi--duck-offline-question)))
          (let* ((default (or (cursed-gotchi--get :duck-server) "claude"))
                 (server (completing-read
                          (format "Which AI server? (claude, copilot, personalserver) [%s]: "
                                  default)
                          cursed-gotchi--duck-servers nil t nil nil default))
                 (note (string-trim (read-string "What's going wrong? (optional) "))))
            (cursed-gotchi--set :duck-server server)
            (setq cursed-gotchi--duck-chat
                  (list :server server :label (plist-get code :label)
                        :dir (plist-get code :dir)
                        :messages (list (cons "user" (cursed-gotchi--duck-opening code note)))))
            (cursed-gotchi--display nil)
            (cursed-gotchi--duck-send))))))))

;;;; Commands

;;;###autoload
(defun cursed-gotchi ()
  "Show your cursed pet; hide it if it is already selected."
  (interactive)
  (let* ((buf (get-buffer cursed-gotchi--buffer-name))
         (win (and buf (get-buffer-window buf))))
    (if (and win (eq win (selected-window)))
        (quit-window nil win)
      (cursed-gotchi--display t))))

(defun cursed-gotchi-pet ()
  "Pet the curse.  It only accepts this every couple of minutes."
  (interactive)
  (cursed-gotchi--ensure-state)
  (let ((now (float-time))
        (name (cursed-gotchi--get :name)))
    (if (< (- now (cursed-gotchi--get :last-pet)) 120)
        (cursed-gotchi--event (format "%s dodges your hand. Too soon." name))
      (cursed-gotchi--set :mood (cursed-gotchi--clamp (+ (cursed-gotchi--get :mood) 8)))
      (cursed-gotchi--set :last-pet now)
      (setq cursed-gotchi--reaction (list 'heart 6))
      (cursed-gotchi--event "♥ *purrs in cursed energy*")
      (cursed-gotchi--save))
    (cursed-gotchi--refresh)))

(defun cursed-gotchi-play ()
  "Play with the pet using hjkl.  It likes that."
  (interactive)
  (cursed-gotchi--ensure-state)
  (let ((key last-command-event))
    (setq cursed-gotchi--reaction (cons 'play (cons 2 key)))
    (cursed-gotchi--set :mood (cursed-gotchi--clamp (+ (cursed-gotchi--get :mood) 0.5)))
    (cursed-gotchi--refresh)))

(defun cursed-gotchi-flinch ()
  "The pet's reaction to arrow keys in its own window."
  (interactive)
  (setq cursed-gotchi--reaction (list 'flinch 4))
  (cursed-gotchi--event "In front of me?! Arrow keys?!")
  (cursed-gotchi--refresh))

(defun cursed-gotchi-rename (name)
  "Rename the pet to NAME."
  (interactive
   (progn (cursed-gotchi--ensure-state)
          (list (read-string "Name your curse: " (cursed-gotchi--get :name)))))
  (unless (string-empty-p (string-trim name))
    (cursed-gotchi--set :name (string-trim name))
    (cursed-gotchi--save)
    (cursed-gotchi--refresh)))

(defun cursed-gotchi-preview ()
  "Cycle the pet window through every form without changing the pet."
  (interactive)
  (let* ((order (mapcar #'car cursed-gotchi--stages))
         (next (if cursed-gotchi--preview
                   (cadr (memq cursed-gotchi--preview order))
                 (car order))))
    (setq cursed-gotchi--preview next)
    (cursed-gotchi--refresh)))

(defun cursed-gotchi-domain-expansion ()
  "Replay the evolution animation."
  (interactive)
  (cursed-gotchi--ensure-state)
  (cursed-gotchi--domain-expansion
   (nth 2 (if cursed-gotchi--preview
              (assq cursed-gotchi--preview cursed-gotchi--stages)
            (cursed-gotchi--stage (cursed-gotchi--get :level))))))

(defun cursed-gotchi-status ()
  "Show the pet's vitals in the echo area."
  (interactive)
  (cursed-gotchi--ensure-state)
  (let ((level (cursed-gotchi--get :level)))
    (message "%s %s · %s Lv %d (%s) · hunger %d%% · mood %d%% · %d xp"
             (car (alist-get (cursed-gotchi--mood-state) cursed-gotchi--moods))
             (cursed-gotchi--get :name)
             (nth 2 (cursed-gotchi--stage level)) level
             (cursed-gotchi--grade level)
             (round (cursed-gotchi--get :hunger))
             (round (cursed-gotchi--get :mood))
             (cursed-gotchi--get :xp))))

(defun cursed-gotchi-reset ()
  "Exorcise the current pet and hatch a new egg."
  (interactive)
  (when (yes-or-no-p "Exorcise your curse and start over from an egg? ")
    (setq cursed-gotchi--state (cursed-gotchi--new-state)
          cursed-gotchi--preview nil)
    (cursed-gotchi--save)
    (cursed-gotchi--refresh)))

;;;###autoload
(define-minor-mode cursed-gotchi-mode
  "Keep a cursed spirit alive: saves feed it, arrow keys upset it."
  :global t
  :group 'cursed-gotchi
  (if cursed-gotchi-mode
      (progn
        (cursed-gotchi--ensure-state)
        (add-hook 'after-save-hook #'cursed-gotchi--after-save)
        (add-hook 'pre-command-hook #'cursed-gotchi--pre-command)
        (add-hook 'kill-emacs-hook #'cursed-gotchi--save)
        (unless (timerp cursed-gotchi--tick-timer)
          (setq cursed-gotchi--tick-timer
                (run-with-timer 60 60 #'cursed-gotchi--tick)))
        (unless (listp global-mode-string)
          (setq global-mode-string (list global-mode-string)))
        (add-to-list 'global-mode-string 'cursed-gotchi--mode-line-string t)
        (cursed-gotchi--update-mode-line))
    (remove-hook 'after-save-hook #'cursed-gotchi--after-save)
    (remove-hook 'pre-command-hook #'cursed-gotchi--pre-command)
    (remove-hook 'kill-emacs-hook #'cursed-gotchi--save)
    (when (timerp cursed-gotchi--tick-timer)
      (cancel-timer cursed-gotchi--tick-timer))
    (setq cursed-gotchi--tick-timer nil)
    (cursed-gotchi--stop-animation)
    (cursed-gotchi-duck-stop)
    (setq global-mode-string
          (delq 'cursed-gotchi--mode-line-string global-mode-string))
    (cursed-gotchi--save)
    (force-mode-line-update t)))

(provide 'cursed-gotchi)
;;; cursed-gotchi.el ends here
