;;; test_spacemacs.el --- light checks on home/.spacemacs  -*- lexical-binding: t -*-

;; Runs in a plain `emacs -Q --batch', without Spacemacs, eat or evil:
;;   emacs -Q --batch -l .unit_tests/test_spacemacs.el -f ert-run-tests-batch-and-exit
;;
;; 1. The file reads cleanly (no unbalanced parens).
;; 2. The features are still there: functions defined, keys bound, hooks added.
;; 3. A few functions that don't need Spacemacs are pulled out of the file
;;    and run on their own, with the packages they call replaced by stubs.

(require 'ert)
(require 'cl-lib)

;; eat's variable, declared special so `let' binds it for the code under
;; test (without this, lexical-binding makes the `let' invisible to it).
(defvar eat-terminal)

(defconst st-file
  (expand-file-name "../home/.spacemacs"
                    (file-name-directory (or load-file-name buffer-file-name))))

(defun st-forms ()
  "All top-level forms in .spacemacs."
  (with-temp-buffer
    (insert-file-contents st-file)
    (set-syntax-table emacs-lisp-mode-syntax-table) ; so ; starts a comment
    (let (forms)
      ;; Skip spaces and comments first: if text is left, it must read as a
      ;; whole form, so a missing ) at the end is an error, not "done".
      (while (progn (forward-comment (buffer-size)) (not (eobp)))
        (push (condition-case nil
                  (read (current-buffer))
                (end-of-file (error "Unbalanced parens: a form in .spacemacs never closes")))
              forms))
      (nreverse forms))))

(defun st-find (head)
  "Every form anywhere in .spacemacs that starts with the symbol HEAD."
  (let (found)
    (cl-labels ((walk (x)
                  (when (consp x)
                    (when (eq (car x) head) (push x found))
                    (while (consp x)
                      (walk (car x))
                      (setq x (cdr x))))))
      (mapc #'walk (st-forms)))
    (nreverse found)))

(defun st-def (head name)
  "The (HEAD NAME ...) form, e.g. (st-def \\='defun \\='my/term-here)."
  (cl-find name (st-find head) :key #'cadr))

(defun st-load (head name)
  "Evaluate the (HEAD NAME ...) form from .spacemacs."
  (let ((form (st-def head name)))
    (unless form (error "%s %s not found in .spacemacs" head name))
    (eval form t)))

(defun st-unquote (x)
  "Strip ' and #' from X."
  (if (and (consp x) (memq (car x) '(quote function))) (cadr x) x))

(defun st-key-command (map key &optional state)
  "Command bound to KEY in MAP by an `evil-define-key' in .spacemacs.
KEY is a vector like [escape] or a string for (kbd ...). STATE, if given,
must be among the states of that `evil-define-key'."
  (cl-loop for form in (st-find 'evil-define-key)
           for states = (st-unquote (nth 1 form))
           when (and (eq (nth 2 form) map)
                     (or (null state) (eq states state)
                         (and (listp states) (memq state states))))
           thereis (cl-loop for (k cmd) on (nthcdr 3 form) by #'cddr
                            when (equal (if (and (consp k) (eq (car k) 'kbd)) (cadr k) k)
                                        key)
                            return (st-unquote cmd))))

;;; 1. Reads cleanly

(ert-deftest st-reads-cleanly ()
  (let ((forms (st-forms)))
    (should (> (length forms) 3))
    (should (st-def 'defun 'dotspacemacs/user-config))))

;;; 2. Features are still there

(ert-deftest st-functions-defined ()
  (dolist (name '(my/eat-send-esc my/eat-paste my/term-mouse-menu my/claude-menu-p
                  my/eat-keep-screen-in-view my/eat-setup my/term-copy my/term-send-esc
                  my/term-space my/term-send my/term-here my/split-window-by-monitor
                  my/git-view-open my/git-view-quit my/startup-layout my/clip-log
                  my/claude-save-for-restart my/claude-resume-after-restart
                  my/term-remember-dir my/startup-pick my/ide-layout my/claude-boot
                  my/claude-here my/claude-share-editor-file))
    (should (st-def 'defun name))))

(ert-deftest st-claude-terminal-keys ()
  "ESC, C-end and C-home reach Claude; C-c C-j enters copy mode."
  (should (eq (st-key-command 'eat-mode-map [escape] 'insert) 'my/eat-send-esc))
  (should (eq (st-key-command 'eat-mode-map [C-end] 'insert) 'eat-self-input))
  (should (eq (st-key-command 'eat-mode-map [C-home] 'insert) 'eat-self-input))
  (should (eq (st-key-command 'eat-mode-map "C-c C-j" 'insert) 'evil-normal-state))
  (should (eq (st-key-command 'eat-mode-map "j" 'insert) 'my/eat-menu-down))
  (should (eq (st-key-command 'eat-mode-map " " 'insert) 'my/term-space)))

(ert-deftest st-terminal-mouse ()
  "Right-click opens the Copy/Paste menu; middle-click pastes nothing."
  (dolist (map '(eat-mode-map term-raw-map))
    (should (eq (st-key-command map [mouse-3] 'insert) 'my/term-mouse-menu))
    (should (eq (st-key-command map [mouse-2] 'insert) 'ignore))))

(ert-deftest st-ansi-term-keys ()
  (should (eq (st-key-command 'term-raw-map [escape] 'insert) 'my/term-send-esc))
  (should (eq (st-key-command 'term-raw-map "C-S-c") 'my/term-copy)))

(ert-deftest st-diff-view-keys ()
  (should (eq (st-key-command 'diff-mode-map "RET" 'normal) 'diff-goto-source))
  (should (eq (st-key-command 'diff-mode-map "<backtab>" 'normal) 'diff-hunk-prev)))

(ert-deftest st-leader-keys ()
  "SPC ' opens the terminal in place; SPC a c c starts Claude."
  (let ((pairs (cl-loop for form in (st-find 'spacemacs/set-leader-keys)
                        append (cl-loop for (k cmd) on (cdr form) by #'cddr
                                        collect (cons k (st-unquote cmd))))))
    (should (eq (cdr (assoc "'" pairs)) 'my/term-here))
    (should (eq (cdr (assoc "acc" pairs)) 'claude-code-ide))))

(ert-deftest st-hooks-and-settings ()
  (let ((hooks (mapcar (lambda (f) (cons (st-unquote (nth 1 f)) (st-unquote (nth 2 f))))
                       (st-find 'add-hook))))
    (should (member '(eat-mode-hook . my/eat-setup-scroll) hooks))
    (should (member '(eat-mode-hook . my/eat-setup) hooks)))
  ;; Claude's input box: no line wrapping in eat, monospace box-drawing font.
  (should (member '(setq-local truncate-lines t) (st-def 'defun 'my/eat-setup)))
  (should (cl-find-if (lambda (f) (equal (st-unquote (nth 2 f)) '(#x2500 . #x259F)))
                      (st-find 'set-fontset-font)))
  ;; Programs in Claude's terminal can't write to the clipboard.
  (should (member '(setq eat-enable-kill-from-terminal nil) (st-find 'setq))))

;;; 3. Functions run on their own

(ert-deftest st-eat-send-esc-sends-escape ()
  (st-load 'defun 'my/eat-send-esc)
  (let (sent (eat-terminal 'fake))
    (cl-letf (((symbol-function 'eat-term-send-string)
               (lambda (_term s) (setq sent s))))
      (my/eat-send-esc))
    (should (equal sent "\e"))))

(ert-deftest st-claude-menu-detection ()
  "j / k only act as arrows when Claude shows a menu footer."
  (st-load 'defun 'my/claude-menu-p)
  (with-temp-buffer
    (setq-local eat-terminal t)
    (insert "Do you trust this folder?\n❯ 1. Yes\n  2. No\n\nEnter to confirm · Esc to cancel\n")
    (should (my/claude-menu-p))
    (erase-buffer)
    (insert "❯ just typing a message with j and k in it\n")
    (should-not (my/claude-menu-p))))

(ert-deftest st-splits-side-by-side-on-landscape ()
  (st-load 'defun 'my/split-window-by-monitor)
  (cl-letf (((symbol-function 'split-window-sensibly)
             (lambda (&optional _w) split-height-threshold)))
    (let ((split-height-threshold 80))
      (cl-letf (((symbol-function 'frame-monitor-workarea) (lambda (&rest _) '(0 0 1920 1080))))
        (should (null (my/split-window-by-monitor))))
      (cl-letf (((symbol-function 'frame-monitor-workarea) (lambda (&rest _) '(0 0 1080 1920))))
        (should (eql (my/split-window-by-monitor) 80))))))

(ert-deftest st-claude-window-snaps-back-to-screen-top ()
  "A Claude window scrolled below the terminal's screen top moves back."
  (st-load 'defun 'my/eat-keep-screen-in-view)
  (with-temp-buffer
    (dotimes (i 100) (insert (format "line %d\n" i)))
    (setq-local eat-terminal 'fake)
    (let ((win (selected-window))
          (screen-top (save-excursion (goto-char (point-min)) (forward-line 40) (point))))
      (set-window-buffer win (current-buffer))
      (cl-letf (((symbol-function 'eat-term-display-beginning) (lambda (_) screen-top)))
        (set-window-start win (+ screen-top 50))
        (my/eat-keep-screen-in-view win (+ screen-top 50))
        (should (= (window-start win) screen-top))
        ;; Scrolling up into scrollback is left alone.
        (set-window-start win 1)
        (my/eat-keep-screen-in-view win 1)
        (should (= (window-start win) 1))))))

(ert-deftest st-git-view-opens-read-only-in-repo ()
  (st-load 'defun 'my/git-view-quit)
  (st-load 'defun 'my/git-view-open)
  (let ((file (make-temp-file "git-view-" nil ".diff"
                              "diff --git a/x b/x\n--- a/x\n+++ b/x\n@@ -1 +1 @@\n-a\n+b\n"))
        (root (make-temp-file "repo-" t))
        quit-key)
    (unwind-protect
        (cl-letf (((symbol-function 'evil-local-set-key)
                   (lambda (_state key cmd) (when (equal key "q") (setq quit-key cmd))))
                  ((symbol-function 'select-frame-set-input-focus) #'ignore))
          (my/git-view-open file root)
          (should (eq major-mode 'diff-mode))
          (should buffer-read-only)
          (should (equal default-directory (file-name-as-directory root)))
          (should (eq quit-key 'my/git-view-quit))
          (kill-buffer))
      (delete-file file)
      (delete-directory root))))

(ert-deftest st-clipboard-log-skips-secrets ()
  (st-load 'defvar 'my/clip-secret-regexp)
  (dolist (secret '("sk-ant-api03-abcdefghijklmnopqrstuvwx"
                    "ghp_abcdefghijklmnopqrstuvwxyz0123456789"
                    "AKIAABCDEFGHIJKLMNOP"))
    (should (string-match-p my/clip-secret-regexp secret)))
  (dolist (plain '("git since yesterday" "(defun my/term-here ())" "hello world"))
    (should-not (string-match-p my/clip-secret-regexp plain))))

;;; 5b. Three quick spaces open the SPC menu

(defvar dotspacemacs-emacs-leader-key)   ; dynamic, like `eat-terminal' above
(ert-deftest st-triple-space-opens-menu-in-claude ()
  "In Claude's terminal: two spaces go to Claude, the third erases them
and presses the leader key instead."
  (dolist (f '(my/term-send my/term-space))
    (st-load 'defun f))
  (st-load 'defvar 'my/term-space-count)
  (st-load 'defvar 'my/term-space-time)
  (let ((sent nil)
        (eat-terminal 'fake)
        (dotspacemacs-emacs-leader-key "M-m")
        (unread-command-events nil)
        (last-command nil))
    (cl-letf (((symbol-function 'eat-term-send-string)
               (lambda (_term s) (push s sent))))
      (dotimes (_ 3)
        (my/term-space)
        (setq last-command 'my/term-space)))
    (should (equal (reverse sent) '(" " " " "\177\177")))
    (should (equal unread-command-events (listify-key-sequence (kbd "M-m"))))))

;;; 6. SPC q r brings Claude back

(defvar my/claude-restart-file)   ; dynamic, so the let below reaches the function

(ert-deftest st-claude-restart-file-roundtrip ()
  "A fresh restart note is read once; a stale one (restart cancelled) is dropped."
  (st-load 'defun 'my/claude-read-restart-file)
  (let ((my/claude-restart-file (make-temp-file "claude-restart" nil ".eld"))
        (sessions '(("/home/me/proj" "70efdf00-d973-4410-ba62-5ca4f911a8da"))))
    (with-temp-file my/claude-restart-file (prin1 sessions (current-buffer)))
    (should (equal (my/claude-read-restart-file) sessions))
    (should-not (file-exists-p my/claude-restart-file))
    (should-not (my/claude-read-restart-file))
    (with-temp-file my/claude-restart-file (prin1 sessions (current-buffer)))
    (set-file-times my/claude-restart-file (time-subtract nil 600))
    (should-not (my/claude-read-restart-file))
    (should-not (file-exists-p my/claude-restart-file))))

;;; Startup layout: which project it opens in

(defvar my/term-dir-file)

(defun st-git (dir &rest args)
  "Run git ARGS in DIR, with a fixed name and email."
  (let ((default-directory dir))
    (apply #'call-process "git" nil nil nil
           "-c" "user.name=t" "-c" "user.email=t@t" args)))

(defun st-commit-old (dir file)
  "Add FILE in repo DIR and commit it, dated 2001."
  (st-git dir "add" file)
  (let ((process-environment
         (append '("GIT_AUTHOR_DATE=@1000000000 +0000"
                   "GIT_COMMITTER_DATE=@1000000000 +0000")
                 process-environment)))
    (st-git dir "commit" "-q" "-m" file)))

(defun st-old-repo (dir)
  "Make DIR a git repo with one file and one commit, both a day old."
  (make-directory dir t)
  (st-git dir "init" "-q")
  (with-temp-file (expand-file-name "old.txt" dir) (insert "old"))
  (set-file-times (expand-file-name "old.txt" dir) (time-subtract nil 86400))
  (st-commit-old dir "old.txt")
  (file-name-as-directory dir))

(defmacro st-with-repos (&rest body)
  "Run BODY with repos A and B (unchanged for a day), file A/a.txt saved an
hour ago, folder B/sub, and the startup-pick functions loaded."
  (declare (indent 0))
  `(let* ((tmp (file-name-as-directory (make-temp-file "st-pick" t)))
          (A (st-old-repo (expand-file-name "A" tmp)))
          (B (st-old-repo (expand-file-name "B" tmp)))
          (a-file (expand-file-name "a.txt" A))
          (b-sub (file-name-as-directory (expand-file-name "sub" B))))
     (dolist (f '(my/real-recent-file my/project-root my/git-root
                  my/repo-changed-after-p my/startup-pick))
       (st-load 'defun f))
     (with-temp-file a-file (insert "a"))
     (set-file-times a-file (time-subtract nil 3600))
     (make-directory b-sub)
     (unwind-protect (progn ,@body)
       (delete-directory tmp t))))

(ert-deftest st-startup-recent-file-wins-by-default ()
  "The terminal's repo hasn't changed since the recent file: the file wins."
  (st-with-repos
    (let ((pick (my/startup-pick (list a-file) b-sub)))
      (should (file-equal-p (plist-get pick :root) A))
      (should (file-equal-p (plist-get pick :file) a-file))
      ;; The terminal joins the project instead of staying in B.
      (should (file-equal-p (plist-get pick :term-dir) A)))))

(ert-deftest st-startup-terminal-wins-when-its-repo-changed ()
  "A file edited in the terminal's repo after the recent file: B wins."
  (st-with-repos
    (with-temp-file (expand-file-name "new.c" b-sub) (insert "int x;"))
    (let ((pick (my/startup-pick (list a-file) b-sub)))
      (should (file-equal-p (plist-get pick :root) B))
      (should-not (plist-get pick :file))          ; no recent file in B
      (should (file-equal-p (plist-get pick :term-dir) b-sub))
      (should (string-match-p "terminal" (plist-get pick :why))))
    ;; A recent file inside B goes in the editor.
    (let* ((b-file (expand-file-name "old.txt" B))
           (pick (my/startup-pick (list a-file b-file) b-sub)))
      (should (file-equal-p (plist-get pick :file) b-file)))))

(ert-deftest st-startup-terminal-wins-on-a-new-commit ()
  (st-with-repos
    (st-git B "commit" "-q" "--allow-empty" "-m" "now")
    (should (file-equal-p (plist-get (my/startup-pick (list a-file) B) :root) B))))

(ert-deftest st-startup-ignored-files-dont-count ()
  "Build output git ignores is not a change."
  (st-with-repos
    (with-temp-file (expand-file-name ".gitignore" B) (insert "*.o\n"))
    (set-file-times (expand-file-name ".gitignore" B) (time-subtract nil 86400))
    (st-commit-old B ".gitignore")
    (with-temp-file (expand-file-name "x.o" B) (insert "obj"))
    (should (file-equal-p (plist-get (my/startup-pick (list a-file) B) :root) A))))

(ert-deftest st-startup-same-repo-keeps-terminal-folder ()
  (st-with-repos
    (let* ((a-sub (file-name-as-directory (expand-file-name "src" A)))
           (_ (make-directory a-sub))
           (pick (my/startup-pick (list a-file) a-sub)))
      (should (file-equal-p (plist-get pick :root) A))
      (should (file-equal-p (plist-get pick :term-dir) a-sub)))))

(ert-deftest st-startup-skips-gone-and-emacs-files ()
  "Deleted files and Emacs's own files are skipped in recent files."
  (st-with-repos
    (let* ((user-emacs-directory (file-name-as-directory (expand-file-name "emacsd" tmp)))
           (own (expand-file-name "session.123" user-emacs-directory)))
      (make-directory user-emacs-directory)
      (with-temp-file own (insert "x"))
      (let ((pick (my/startup-pick (list own (expand-file-name "gone.txt" A) a-file) nil)))
        (should (file-equal-p (plist-get pick :file) a-file))))))

(ert-deftest st-startup-terminal-outside-git-never-wins ()
  "A terminal folder outside any repo (e.g. home) doesn't compete."
  (st-with-repos
    (let ((plain (file-name-as-directory (expand-file-name "plain" tmp))))
      (make-directory plain)
      (with-temp-file (expand-file-name "new" plain) (insert "x"))
      (should (file-equal-p (plist-get (my/startup-pick (list a-file) plain) :root) A))
      ;; With no recent files at all, it's still used.
      (should (file-equal-p (plist-get (my/startup-pick nil plain) :root) plain)))))

(ert-deftest st-term-folder-saved-and-read-back ()
  (st-load 'defun 'my/term-remember-dir)
  (st-load 'defun 'my/saved-term-dir)
  (let ((my/term-dir-file (make-temp-file "term-dir" nil ".eld"))
        (dir (file-name-as-directory (make-temp-file "term-cwd" t))))
    (unwind-protect
        (with-temp-buffer
          (setq major-mode 'term-mode
                default-directory dir)
          (my/term-remember-dir "ignored message")
          (should (equal (my/saved-term-dir) dir))
          ;; Only terminals count.
          (setq major-mode 'fundamental-mode default-directory "/")
          (put 'my/term-remember-dir 'saved nil)
          (my/term-remember-dir)
          (should (equal (my/saved-term-dir) dir))
          ;; A folder that's gone is not used.
          (delete-directory dir)
          (should-not (my/saved-term-dir)))
      (delete-file my/term-dir-file))))

(ert-deftest st-explorer-a-shows-claude ()
  (should (cl-find-if (lambda (f) (and (eq (nth 1 f) 'evil-treemacs-state-map)
                                       (equal (nth 2 f) '(kbd "a"))
                                       (eq (st-unquote (nth 3 f)) 'my/claude-here)))
                      (st-find 'define-key))))

;;; test_spacemacs.el ends here
