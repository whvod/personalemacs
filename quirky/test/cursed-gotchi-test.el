;;; cursed-gotchi-test.el --- Tests for cursed-gotchi -*- lexical-binding: t; -*-

;; Run:  emacs -Q --batch -L quirky -l quirky/test/cursed-gotchi-test.el \
;;         -f ert-run-tests-batch-and-exit

;;; Code:

(require 'ert)
(require 'cursed-gotchi)

(defmacro cursed-gotchi-test--with-pet (&rest body)
  "Run BODY with a fresh pet born at t=0 and a throwaway state file."
  (declare (indent 0))
  `(let* ((dir (make-temp-file "gotchi" t))
          (cursed-gotchi-state-file (expand-file-name "state.eld" dir))
          (cursed-gotchi-chatty nil)
          (cursed-gotchi-popup-on-evolve nil)
          (cursed-gotchi--state (cursed-gotchi--new-state 0))
          (cursed-gotchi--event-line nil)
          (cursed-gotchi--idle-line nil)
          (cursed-gotchi--reaction nil)
          (cursed-gotchi--banner nil)
          (cursed-gotchi--preview nil)
          (cursed-gotchi--expansion 0)
          (cursed-gotchi--anim-timer nil))
     (unwind-protect (progn ,@body)
       (cursed-gotchi--stop-animation)
       (when (get-buffer cursed-gotchi--buffer-name)
         (kill-buffer cursed-gotchi--buffer-name))
       (delete-directory dir t))))

(ert-deftest cursed-gotchi-sprites-are-rectangular-and-known ()
  (dolist (sprite cursed-gotchi--sprites)
    (let ((width (length (cadr sprite))))
      (dolist (row (cdr sprite))
        (should (equal (list (car sprite) width) (list (car sprite) (length row))))
        (dolist (ch (string-to-list row))
          (should (or (memq ch '(?. ?E))
                      (assq ch cursed-gotchi--palette))))))))

(ert-deftest cursed-gotchi-level-curve ()
  (should (= 1 (cursed-gotchi--level-for-xp 0)))
  (should (= 1 (cursed-gotchi--level-for-xp 59)))
  (should (= 2 (cursed-gotchi--level-for-xp 60)))
  (should (= 3 (cursed-gotchi--level-for-xp 240)))
  (should (= 9 (cursed-gotchi--level-for-xp 4859)))
  (should (= 10 (cursed-gotchi--level-for-xp 4860)))
  (should (= 10 (cursed-gotchi--level-for-xp 999999))))

(ert-deftest cursed-gotchi-stages-follow-levels ()
  (should (equal '(egg egg grub grub grub wyrm wyrm wyrm wyrm gojo)
                 (mapcar (lambda (l) (car (cursed-gotchi--stage l)))
                         (number-sequence 1 10)))))

(ert-deftest cursed-gotchi-meal-then-snack ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--feed 1000 "a.el")
    (should (= 1 (cursed-gotchi--get :meals)))
    (should (= 15 (cursed-gotchi--get :xp)))   ; mood 70 is happy: x1.5
    (should (= 100 (cursed-gotchi--get :hunger)))
    (cursed-gotchi--feed 1010 "a.el")          ; inside the cooldown
    (should (= 1 (cursed-gotchi--get :meals)))
    (should (= 1 (cursed-gotchi--get :snacks)))
    (should (= 15 (cursed-gotchi--get :xp)))
    (cursed-gotchi--feed 1031 "a.el")          ; cooldown over
    (should (= 2 (cursed-gotchi--get :meals)))))

(ert-deftest cursed-gotchi-sad-pets-learn-slower ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :mood 10.0)
    (cursed-gotchi--feed 1000 "a.el")
    (should (= 5 (cursed-gotchi--get :xp)))))

(ert-deftest cursed-gotchi-only-user-saves-feed ()
  (cursed-gotchi-test--with-pet
    (let ((this-command nil))                  ; e.g. auto-save-visited timer
      (cursed-gotchi--after-save))
    (should (= 0 (cursed-gotchi--get :meals)))
    (let ((this-command 'evil-ex))             ; :w
      (cursed-gotchi--after-save))
    (should (= 1 (cursed-gotchi--get :meals)))))

(ert-deftest cursed-gotchi-saving-a-real-file-feeds ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi-mode 1)
    (unwind-protect
        (let ((file (make-temp-file "gotchi-food" nil ".txt")))
          (unwind-protect
              (with-current-buffer (find-file-noselect file)
                (insert "hello")
                (let ((this-command 'save-buffer))
                  (save-buffer))
                (kill-buffer))
            (delete-file file))
          (should (= 1 (cursed-gotchi--get :meals))))
      (cursed-gotchi-mode -1))))

(ert-deftest cursed-gotchi-arrow-keys-hurt ()
  (cursed-gotchi-test--with-pet
    (with-temp-buffer
      (let ((last-command-event 'left) (this-command 'left-char))
        (cursed-gotchi--pre-command))
      (let ((last-command-event 'C-down) (this-command 'forward-paragraph))
        (cursed-gotchi--pre-command)))
    (should (= 2 (cursed-gotchi--get :betrayals)))
    (should (= 66 (cursed-gotchi--get :mood)))
    (should (eq 'sulking (cursed-gotchi--mood-state)))))

(ert-deftest cursed-gotchi-arrows-forgiven-in-shells ()
  (require 'comint)
  (cursed-gotchi-test--with-pet
    (with-temp-buffer
      (comint-mode)
      (let ((last-command-event 'up) (this-command 'comint-previous-input))
        (cursed-gotchi--pre-command)))
    (should (= 0 (cursed-gotchi--get :betrayals)))))

(ert-deftest cursed-gotchi-hjkl-counts ()
  (cursed-gotchi-test--with-pet
    (with-temp-buffer
      (let ((last-command-event ?j) (this-command 'evil-next-line))
        (cursed-gotchi--pre-command))
      ;; j typed into text is not a motion.
      (let ((last-command-event ?j) (this-command 'self-insert-command))
        (cursed-gotchi--pre-command)))
    (should (= 1 (cursed-gotchi--get :hjkl)))))

(ert-deftest cursed-gotchi-hunger-ticks-down ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :hunger 50.0)
    (cursed-gotchi--set :last-tick 0)
    (cursed-gotchi--tick 180)                  ; 3 min at 20/h = 1 point
    (should (< (abs (- 49.0 (cursed-gotchi--get :hunger))) 1e-9))))

(ert-deftest cursed-gotchi-sleeps-at-half-rate ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :hunger 80.0)
    (cursed-gotchi--set :last-tick 0)
    (cursed-gotchi--tick (* 2 3600))           ; long gap = suspended
    (should (< (abs (- 60.0 (cursed-gotchi--get :hunger))) 1e-9))
    (should (= 70 (cursed-gotchi--get :mood)))))

(ert-deftest cursed-gotchi-starves-without-dying ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :hunger 0.0)
    (should (eq 'starving (cursed-gotchi--mood-state 0)))
    (cursed-gotchi--feed 1000 "rescue.el")
    (should (= 25 (cursed-gotchi--get :hunger)))))

(ert-deftest cursed-gotchi-save-load-roundtrip ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :name "Ugo \"the\" %s curse")
    (cursed-gotchi--set :xp 1234)
    (cursed-gotchi--save)
    (setq cursed-gotchi--state nil)
    (cursed-gotchi--load 0)
    (should (equal "Ugo \"the\" %s curse" (cursed-gotchi--get :name)))
    (should (= 1234 (cursed-gotchi--get :xp)))))

(ert-deftest cursed-gotchi-old-save-files-gain-new-keys ()
  (cursed-gotchi-test--with-pet
    (with-temp-file cursed-gotchi-state-file
      (prin1 '(:version 1 :name "Old" :xp 5 :hunger 10.0 :last-tick 0)
             (current-buffer)))
    (setq cursed-gotchi--state nil)
    (cursed-gotchi--load 0)
    (should (equal "Old" (cursed-gotchi--get :name)))
    (should (= 0 (cursed-gotchi--get :betrayals)))))

(ert-deftest cursed-gotchi-corrupt-save-hatches-new-egg ()
  (cursed-gotchi-test--with-pet
    (with-temp-file cursed-gotchi-state-file (insert "(((not lisp"))
    (setq cursed-gotchi--state nil)
    (let ((inhibit-message t)) (cursed-gotchi--load 0))
    (should (= 0 (cursed-gotchi--get :xp)))))

(ert-deftest cursed-gotchi-evolves-with-domain-expansion ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :xp 235)
    (cursed-gotchi--set :level 2)
    (cursed-gotchi--feed 1000 "big-refactor.el")
    (should (= 3 (cursed-gotchi--get :level)))
    (should (eq 'grub (car (cursed-gotchi--stage (cursed-gotchi--get :level)))))
    (should (> cursed-gotchi--expansion 0))
    (should (equal "Grub" cursed-gotchi--expansion-into))))

(ert-deftest cursed-gotchi-level-up-without-evolving-shows-banner ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--set :xp 55)
    (cursed-gotchi--feed 1000 "a.el")
    (should (= 2 (cursed-gotchi--get :level)))
    (should (= 0 cursed-gotchi--expansion))
    (should (string-match-p "LEVEL UP" (car cursed-gotchi--banner)))))

(ert-deftest cursed-gotchi-renders-every-form ()
  (cursed-gotchi-test--with-pet
    (get-buffer-create cursed-gotchi--buffer-name)
    (with-current-buffer cursed-gotchi--buffer-name (cursed-gotchi-view-mode))
    (dolist (stage '(egg grub wyrm gojo))
      (setq cursed-gotchi--preview stage)
      (dotimes (f 16)
        (setq cursed-gotchi--frame f)
        (cursed-gotchi--render))
      (with-current-buffer cursed-gotchi--buffer-name
        (should (string-match-p (nth 2 (assq stage cursed-gotchi--stages))
                                (buffer-string)))))
    (setq cursed-gotchi--expansion 5 cursed-gotchi--expansion-into "Gojo")
    (cursed-gotchi--render)
    (with-current-buffer cursed-gotchi--buffer-name
      (should (string-match-p "E X P A N S I O N" (buffer-string))))))

(ert-deftest cursed-gotchi-mode-line ()
  (cursed-gotchi-test--with-pet
    (cursed-gotchi--update-mode-line)
    (should (string-match-p "Lv1 ■■■■□" cursed-gotchi--mode-line-string))))

(ert-deftest cursed-gotchi-mode-toggles-cleanly ()
  (cursed-gotchi-test--with-pet
    (let ((global-mode-string nil))
      (cursed-gotchi-mode 1)
      (should (memq #'cursed-gotchi--after-save after-save-hook))
      (should (memq 'cursed-gotchi--mode-line-string global-mode-string))
      (should (timerp cursed-gotchi--tick-timer))
      (cursed-gotchi-mode -1)
      (should-not (memq #'cursed-gotchi--after-save after-save-hook))
      (should-not (memq #'cursed-gotchi--pre-command pre-command-hook))
      (should-not (memq 'cursed-gotchi--mode-line-string global-mode-string))
      (should-not cursed-gotchi--tick-timer))))

;;; cursed-gotchi-test.el ends here
