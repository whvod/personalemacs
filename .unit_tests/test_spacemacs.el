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
                  my/claude-here my/claude-share-editor-file
                  my/quit-fresh my/note-fresh-start my/take-fresh-start-note
                  my/fresh-pick my/show-in my/claude-buffer-p my/window-layout-toggle
                  my/layout-frame-p my/layout-frame my/layout-frame-build
                  my/note-client-files my/layout-client-frame my/claude-show-running
                  my/org-meta-return-below
                  my/ide-open my/ide-build my/ide-terminal my/ide-ai-toggle
                  my/ide-ai-switch my/ide-ai-show my/ide-ai-check
                  my/ide-copilot-buffer my/ide-server-buffer my/ide-server-from-url
                  my/ide-role-window my/repo-file my/ide-kind my/ide-compile my/ide-run
                  my/ide-debug my/ide-ccs-window my/ide-merge my/ide-merge-claude
                  my/ide-paste-image my/ide-ocr-to-clipboard my/ide-grab-image
                  my/ide-forget-layout my/ide-fresh-workspace my/ide-explorer-width
                  my/ide-merge-done))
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

(ert-deftest st-terminal-blue-is-light ()
  "ANSI blue and bright blue are set light enough to read on black."
  (require 'ansi-color)
  (st-load 'defconst 'my/term-blue)
  (st-load 'defconst 'my/term-bright-blue)
  (let ((faces (cl-loop for f in (st-find 'set-face-attribute)
                        collect (st-unquote (nth 1 f)))))
    (should (memq 'ansi-color-blue faces))
    (should (memq 'ansi-color-bright-blue faces)))
  ;; Relative luminance well above blue2's ~0.07.
  (dolist (c (list (symbol-value 'my/term-blue) (symbol-value 'my/term-bright-blue)))
    (let ((rgb (color-name-to-rgb c)))
      (should (> (+ (* 0.2126 (nth 0 rgb)) (* 0.7152 (nth 1 rgb)) (* 0.0722 (nth 2 rgb)))
                 0.3)))))

(ert-deftest st-diff-view-keys ()
  (should (eq (st-key-command 'diff-mode-map "RET" 'normal) 'diff-goto-source))
  (should (eq (st-key-command 'diff-mode-map "<backtab>" 'normal) 'diff-hunk-prev)))

(ert-deftest st-leader-keys ()
  "SPC ' opens the terminal in place; SPC a c c starts Claude."
  (let ((pairs (cl-loop for form in (st-find 'spacemacs/set-leader-keys)
                        append (cl-loop for (k cmd) on (cdr form) by #'cddr
                                        collect (cons k (st-unquote cmd))))))
    (should (eq (cdr (assoc "'" pairs)) 'my/term-here))
    (should (eq (cdr (assoc "acc" pairs)) 'claude-code-ide))
    (should (eq (cdr (assoc "w+" pairs)) 'my/window-layout-toggle))
    (should (eq (cdr (assoc "aii" pairs)) 'my/ide-open))
    (should (eq (cdr (assoc "aia" pairs)) 'my/ide-ai-toggle))
    (should (eq (cdr (assoc "ais" pairs)) 'my/ide-ai-switch))))

(ert-deftest st-org-alt-enter-key ()
  "Alt-Enter in an Org file, normal state, adds the new heading below."
  (should (eq (st-key-command 'org-mode-map "M-RET" 'normal) 'my/org-meta-return-below))
  (should (eq (st-key-command 'org-mode-map "<M-return>" 'normal) 'my/org-meta-return-below)))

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

;;; SPC q q starts fresh, SPC q r keeps the project

(defvar my/fresh-start-file)

(ert-deftest st-quit-fresh-wired ()
  "SPC q q and q Q are wrapped; the note is written on exit; q r isn't wrapped."
  (let ((advised (mapcar (lambda (f) (cons (st-unquote (nth 1 f)) (st-unquote (nth 3 f))))
                         (st-find 'advice-add))))
    (should (member '(spacemacs/prompt-kill-emacs . my/quit-fresh) advised))
    (should (member '(spacemacs/kill-emacs . my/quit-fresh) advised))
    (should-not (cl-find-if (lambda (a) (and (eq (cdr a) 'my/quit-fresh)
                                             (string-match-p "restart" (symbol-name (car a)))))
                            advised)))
  (should (cl-find-if (lambda (f) (and (eq (st-unquote (nth 1 f)) 'kill-emacs-hook)
                                       (eq (st-unquote (nth 2 f)) 'my/note-fresh-start)))
                      (st-find 'add-hook))))

(ert-deftest st-fresh-start-note ()
  "Only a quit through SPC q q leaves the note; it is read once."
  (st-load 'defvar 'my/quitting-fresh)   ; special everywhere, as in Emacs
  (dolist (f '(my/quit-fresh my/note-fresh-start my/take-fresh-start-note))
    (st-load 'defun f))
  (let ((my/fresh-start-file (expand-file-name "fresh-start" (make-temp-file "st-fresh" t))))
    ;; A restart (or closing the window): no note.
    (my/note-fresh-start)
    (should-not (my/take-fresh-start-note))
    ;; SPC q q: the exit inside it leaves the note.
    (my/quit-fresh #'my/note-fresh-start)
    (should (file-exists-p my/fresh-start-file))
    (should (my/take-fresh-start-note))
    (should-not (file-exists-p my/fresh-start-file))
    (should-not (my/take-fresh-start-note))))

;;; Layout windows take only their own buffers

(ert-deftest st-show-in-only-claims-wanted-buffers ()
  "Claude's display rule takes Claude, not the home screen."
  (dolist (f '(my/show-in my/claude-buffer-p))
    (st-load 'defun f))
  (let* ((win (selected-window))
         (action (my/show-in win #'my/claude-buffer-p))
         (fn (car action))
         (tree (get-buffer-create "*claude-code[test]*"))
         (home (get-buffer-create "*spacemacs*")))
    (unwind-protect
        (progn
          (should-not (funcall fn home nil))
          (should-not (eq (window-buffer win) home))
          (should (eq (funcall fn tree nil) win))
          (should (eq (window-buffer win) tree)))
      (kill-buffer tree)
      (kill-buffer home)))
  (should (my/claude-buffer-p (get-buffer-create "*claude-code[proj]*")))
  (should-not (my/claude-buffer-p (get-buffer-create "*Messages*")))
  (kill-buffer "*claude-code[proj]*"))

(defun st-two-windows-beside-explorer (stacked)
  "Frame with a treemacs-like side window on the left and two windows,
STACKED or side by side. Returns (EXPLORER A B)."
  (delete-other-windows)
  (let* ((a (selected-window))
         (b (split-window a nil (if stacked 'below 'right)))
         (explorer (display-buffer-in-side-window
                    (get-buffer-create " *Treemacs-Buffer-test*")
                    '((side . left) (window-width . 25)
                      (window-parameters . ((no-delete-other-windows . t)))))))
    (set-window-buffer a (get-buffer-create "editor"))
    (set-window-buffer b (get-buffer-create "other"))
    (list explorer a b)))

(ert-deftest st-window-toggle-skips-the-explorer ()
  "SPC w + flips the two windows and leaves the explorer on the left."
  (st-load 'defun 'my/window-layout-toggle)
  (set-frame-size (selected-frame) 200 50)
  (unwind-protect
      (cl-destructuring-bind (explorer a _b) (st-two-windows-beside-explorer t)
        ;; Spacemacs's own toggle fails here: that is the bug.
        (should-error (delete-other-windows explorer))
        (my/window-layout-toggle)
        (let ((other (get-buffer-window "other")))
          (should (window-combined-p a t))            ; now side by side
          (should (< (car (window-edges a)) (car (window-edges other)))))
        (my/window-layout-toggle)
        (should (window-combined-p a))                ; stacked again
        (should (window-live-p explorer))
        (should (eq (window-parameter explorer 'window-side) 'left))
        (should (equal (mapcar (lambda (w) (buffer-name (window-buffer w)))
                               (window-list nil 'nomini a))
                       '("editor" "other" " *Treemacs-Buffer-test*"))))
    (delete-other-windows (get-buffer-window "editor"))
    (when-let ((w (get-buffer-window " *Treemacs-Buffer-test*"))) (delete-window w))))

(ert-deftest st-window-toggle-needs-two-windows ()
  (st-load 'defun 'my/window-layout-toggle)
  (set-frame-size (selected-frame) 200 50)
  (delete-other-windows)
  (should-error (my/window-layout-toggle) :type 'user-error)
  (split-window nil nil 'right)
  (split-window nil nil 'below)
  (should-error (my/window-layout-toggle) :type 'user-error)
  (delete-other-windows))

(ert-deftest st-fresh-pick-is-home ()
  "After SPC q q the layout opens in ~ with the home screen in the editor."
  (st-load 'defun 'my/fresh-pick)
  (let ((pick (my/fresh-pick)))
    (should (equal (plist-get pick :root) (expand-file-name "~/")))
    (should (equal (plist-get pick :term-dir) (expand-file-name "~/")))
    (should-not (plist-get pick :file))
    (should (plist-get pick :home))))

;;; Every new window gets the layout, behind the cutscene

(defvar my/client-files)
(defvar spacemacs-buffer-name)

(ert-deftest st-client-frames-get-the-layout ()
  "Every emacsclient window is hooked (not just the first); files are noted."
  (let ((hooks (mapcar (lambda (f) (cons (st-unquote (nth 1 f)) (st-unquote (nth 2 f))))
                       (st-find 'add-hook)))
        (advised (mapcar (lambda (f) (cons (st-unquote (nth 1 f)) (st-unquote (nth 3 f))))
                         (st-find 'advice-add))))
    (should (member '(server-after-make-frame-hook . my/layout-client-frame) hooks))
    (should (member '(server-execute . my/note-client-files) advised))
    ;; The hook is never removed again (that left the 2nd window bare).
    (should-not (cl-find-if (lambda (f) (eq (st-unquote (nth 1 f)) 'server-after-make-frame-hook))
                            (st-find 'remove-hook))))
  (st-load 'defvar 'my/client-files)
  (st-load 'defun 'my/note-client-files)
  (should (equal (my/note-client-files (lambda (_proc files &rest _) (list files my/client-files))
                                       'proc '("a.c") nil nil)
                 '(("a.c") ("a.c"))))
  (should-not my/client-files))

(ert-deftest st-layout-frame-p-needs-a-bare-graphical-window ()
  "Only graphical, not-yet-laid-out windows showing the home screen qualify."
  (st-load 'defun 'my/layout-frame-p)
  (let ((spacemacs-buffer-name "*spacemacs*")
        (frame (selected-frame)))
    (delete-other-windows)
    (switch-to-buffer (get-buffer-create "*spacemacs*"))
    (unwind-protect
        (progn
          ;; The batch terminal isn't graphical.
          (should-not (my/layout-frame-p frame))
          (cl-letf (((symbol-function 'display-graphic-p) (lambda (&rest _) t)))
            (should (my/layout-frame-p frame))
            (set-frame-parameter frame 'my/laid-out t)
            (should-not (my/layout-frame-p frame))
            (set-frame-parameter frame 'my/laid-out nil)
            (switch-to-buffer (get-buffer-create "notes.org"))
            (should-not (my/layout-frame-p frame))
            (switch-to-buffer "*spacemacs*")
            (split-window)
            (should-not (my/layout-frame-p frame))))
      (set-frame-parameter frame 'my/laid-out nil)
      (delete-other-windows)
      (kill-buffer "notes.org")
      (kill-buffer "*spacemacs*"))))

(ert-deftest st-second-window-shares-claude ()
  "With a Claude already running in the project, the boot shows it."
  (dolist (f '(my/claude-boot my/claude-show-running))
    (st-load 'defun f))
  (let* ((buf (get-buffer-create "*claude-code[proj]*"))
         (started nil)
         (win (selected-window)))
    (unwind-protect
        (cl-letf (((symbol-function 'require) #'ignore)
                  ((symbol-function 'my/claude-read-restart-file) #'ignore)
                  ((symbol-function 'my/claude-session-in)
                   (lambda (root) (and (equal root "/proj/") 'session)))
                  ((symbol-function 'claude-code-ide-mcp-session-buffer)
                   (lambda (_s) buf))
                  ((symbol-function 'my/claude-start)
                   (lambda (&rest args) (push args started))))
          (my/claude-boot win "/proj/")
          (should (eq (window-buffer win) buf))
          (should-not started)
          (my/claude-boot win "/other/")
          (should (equal started (list (list "/other/" nil win)))))
      (kill-buffer buf))))

;;; The cutscene covers the window from the start

(ert-deftest st-startup-files-p ()
  "Files on the command line count; options and their values don't."
  (st-load 'defun 'my/startup-files-p)
  (let ((command-line-args '("emacs")))
    (should-not (my/startup-files-p)))
  ;; SPC q r starts Emacs like this.
  (let ((command-line-args '("emacs" "--resume-layouts" "--restart-emacs-desktop"
                             "/tmp/restart-emacs-desktopX" "--eval" "(foo)")))
    (should-not (my/startup-files-p)))
  (let ((command-line-args '("emacs" "+12" "notes.org")))
    (should (my/startup-files-p))))

(ert-deftest st-early-cover-is-held-and-only-at-startup ()
  "user-init covers the GUI's window, held, and only during startup."
  (let* ((init (st-def 'defun 'dotspacemacs/user-init))
         (calls nil))
    (cl-labels ((walk (x) (when (consp x)
                            (when (eq (car x) 'gojo-splash-start) (push x calls))
                            (while (consp x) (walk (car x)) (setq x (cdr x))))))
      (walk init))
    (should (equal calls '((gojo-splash-start (selected-frame) nil 'hold))))
    (should (string-match-p "after-init-time" (format "%S" init)))
    (should (string-match-p "my/startup-files-p" (format "%S" init)))))

(defvar st-released)
(defvar st-stopped)

(ert-deftest st-layout-build-releases-the-cutscene ()
  "The held cutscene plays on once the build is over, even a failed one."
  (st-load 'defun 'my/layout-frame-build)
  (let ((st-released nil))
    (cl-letf (((symbol-function 'my/take-fresh-start-note) #'ignore)
              ((symbol-function 'my/startup-pick-now) (lambda () (error "No project")))
              ((symbol-function 'my/ide-layout) #'ignore)
              ((symbol-function 'gojo-splash-release) (lambda (f) (setq st-released f))))
      (my/layout-frame-build (selected-frame))
      (should (eq st-released (selected-frame))))))

(ert-deftest st-layout-frame-holds-or-uncovers ()
  "A window that gets the layout is covered, held; one that doesn't is uncovered."
  (st-load 'defun 'my/layout-frame)
  (let ((st-stopped nil) (started nil) (timers nil)
        (frame (selected-frame)))
    (cl-letf (((symbol-function 'gojo-splash-stop) (lambda (f) (setq st-stopped f)))
              ((symbol-function 'gojo-splash-start) (lambda (&rest a) (setq started a)))
              ((symbol-function 'run-with-timer) (lambda (&rest a) (push a timers)))
              ((symbol-function 'set-frame-parameter) #'ignore))
      (cl-letf (((symbol-function 'my/layout-frame-p) #'ignore))
        (my/layout-frame frame)
        (should (eq st-stopped frame))
        (should-not started)
        (should-not timers))
      (setq st-stopped nil)
      (cl-letf (((symbol-function 'my/layout-frame-p) (lambda (_) t)))
        (my/layout-frame frame)
        (should-not st-stopped)
        (should (equal started (list frame nil 'hold)))
        (should (equal (car timers) (list 0.3 nil #'my/layout-frame-build frame)))))))

;;; Alt-Enter in Org

(defun st-org-alt-enter (text &optional line)
  "TEXT after Alt-Enter with the cursor at the start of LINE (default 1),
and NEW typed. Real Org; evil's insert state stubbed."
  (require 'org)
  (st-load 'defun 'my/org-meta-return-below)
  (with-temp-buffer
    (org-mode)
    (insert text)
    (goto-char (point-min))
    (forward-line (1- (or line 1)))
    (cl-letf (((symbol-function 'evil-insert-state) #'ignore))
      (my/org-meta-return-below))
    (insert "NEW")
    (buffer-string)))

(ert-deftest st-org-alt-enter-heading-goes-below ()
  "At the start of a heading the new one goes below, after its notes."
  (should (equal (st-org-alt-enter "* TODO a\n* TODO b\n")
                 "* TODO a\n* NEW\n* TODO b\n"))
  (should (equal (st-org-alt-enter "* TODO a\nnotes\n** child\n* TODO b\n")
                 "* TODO a\nnotes\n** child\n* NEW\n* TODO b\n"))
  (should (equal (st-org-alt-enter "* a\n** x\n** y\n" 2)
                 "* a\n** x\n** NEW\n** y\n")))

(ert-deftest st-org-alt-enter-item-goes-below ()
  "At the start of a list item the new one goes below it, never splitting
it; a [ ] box carries over."
  (should (equal (st-org-alt-enter "- [ ] a\n  more a\n- [ ] b\n")
                 "- [ ] a\n  more a\n- [ ] NEW\n- [ ] b\n"))
  (should (equal (st-org-alt-enter "* h\n- a\n  - sub\n- b\n" 2)
                 "* h\n- a\n  - sub\n- NEW\n- b\n")))

;;; ide-mode (SPC a i)

(ert-deftest st-ide-server-url ()
  "quirky-ai.serverUrl is split for gptel the way ai_backends.py posts to it."
  (st-load 'defun 'my/ide-server-from-url)
  (should (equal (my/ide-server-from-url "http://host:11434/v1")
                 '("http" "host:11434" "/v1/chat/completions")))
  (should (equal (my/ide-server-from-url "https://ai.example.org/v1/")
                 '("https" "ai.example.org" "/v1/chat/completions")))
  (should (equal (my/ide-server-from-url "http://host:8080/")
                 '("http" "host:8080" "/chat/completions")))
  (should-error (my/ide-server-from-url nil) :type 'user-error)
  (should-error (my/ide-server-from-url "host:11434/v1") :type 'user-error))

(ert-deftest st-ide-ai-pane-toggles ()
  "SPC a i a: opens Claude on the right without asking; then hides it (back
to the editor), and shows the same chat again."
  (dolist (f '(my/ide-ai-window my/ide-role-window my/ide-ai-toggle my/ide-ai-show))
    (st-load 'defun f))
  (set-frame-size (selected-frame) 200 50)
  (delete-other-windows)
  (set-frame-parameter nil 'my/ide-ai nil)
  (set-window-parameter (selected-window) 'my/role 'editor)
  (let ((asked 0)
        (editor (selected-window))
        (chat (get-buffer-create "*claude-code[proj]*")))
    (unwind-protect
        (cl-letf (((symbol-function 'my/ide-root) (lambda () "/tmp/proj/"))
                  ((symbol-function 'my/ide-ai-check) #'ignore)
                  ((symbol-function 'completing-read)
                   (lambda (&rest _) (cl-incf asked) "copilot"))
                  ((symbol-function 'my/claude-show-running)
                   (lambda (win _root) (set-window-buffer win chat) t)))
          (my/ide-ai-toggle)
          (should (= asked 0))
          (let ((pane (my/ide-ai-window)))
            (should pane)
            (should (eq (window-buffer pane) chat))
            (should (eq (selected-window) pane))
            (should (> (car (window-edges pane)) 0))       ; on the right
            (should (= 2 (length (window-list nil 'nomini)))))
          (my/ide-ai-toggle)
          (should-not (my/ide-ai-window))
          (should (eq (selected-window) editor))
          (should (buffer-live-p chat))           ; hidden, still running
          (my/ide-ai-toggle)
          (should (= asked 0))
          (should (eq (window-buffer (my/ide-ai-window)) chat)))
      (set-frame-parameter nil 'my/ide-ai nil)
      (delete-other-windows)
      (set-window-parameter (selected-window) 'my/role nil)
      (kill-buffer chat))))

(ert-deftest st-ide-ai-pane-not-opened-on-error ()
  "If the AI can't start (say Copilot isn't installed), no empty pane is left."
  (dolist (f '(my/ide-ai-window my/ide-ai-show))
    (st-load 'defun f))
  (set-frame-size (selected-frame) 200 50)
  (delete-other-windows)
  (cl-letf (((symbol-function 'my/ide-root) (lambda () "/tmp/proj/"))
            ((symbol-function 'my/ide-ai-check) #'ignore)
            ((symbol-function 'my/ide-copilot-buffer)
             (lambda (_) (error "copilot exited"))))
    (should-error (my/ide-ai-show "copilot"))
    (should-not (my/ide-ai-window))
    (should (= 1 (length (window-list nil 'nomini))))))

;;; ide-mode: build / run, merge, images

(ert-deftest st-ide-keys ()
  "SPC a i b/r/d/D/m/M/p/o, and Ctrl+Alt+B in Claude's and the IDE's terminals."
  (let ((pairs (cl-loop for form in (st-find 'spacemacs/set-leader-keys)
                        append (cl-loop for (k cmd) on (cdr form) by #'cddr
                                        collect (cons k (st-unquote cmd))))))
    (dolist (want '(("aib" . my/ide-compile) ("air" . my/ide-run)
                    ("aid" . my/ide-debug) ("aiD" . my/ide-ccs-window)
                    ("aim" . my/ide-merge) ("aiM" . my/ide-merge-claude)
                    ("aip" . my/ide-paste-image) ("aio" . my/ide-ocr-to-clipboard)))
      (should (eq (cdr (assoc (car want) pairs)) (cdr want)))))
  (should (eq (st-key-command 'eat-mode-map "C-M-b" 'insert) 'my/ide-ai-toggle))
  (should (eq (st-key-command 'term-raw-map "C-M-b" 'insert) 'my/ide-ai-toggle))
  (should (cl-find-if (lambda (f) (equal (cdr f) '((kbd "C-M-b") #'my/ide-ai-toggle)))
                      (st-find 'global-set-key))))

(ert-deftest st-ide-c-layer ()
  "The c-c++ layer is on, with clangd."
  (should (cl-find-if (lambda (f) (equal f '(c-c++ :variables c-c++-backend 'lsp-clangd)))
                      (st-find 'quote)
                      :key (lambda (q) (and (listp (cadr q))
                                            (cl-find-if (lambda (x) (eq (car-safe x) 'c-c++))
                                                        (cadr q)))))))

(defmacro st-in-temp-dir (&rest body)
  "Run BODY with `dir' bound to a fresh temporary folder, removed after."
  `(let ((dir (file-name-as-directory (make-temp-file "st-ide" t))))
     (unwind-protect (progn ,@body)
       (delete-directory dir t))))

(ert-deftest st-ide-kind ()
  "A .ccsproject makes a CCS project, a Makefile a make one, else a lone file."
  (st-load 'defun 'my/ide-kind)
  (st-in-temp-dir
   (should (eq (my/ide-kind dir) 'file))
   (write-region "" nil (expand-file-name "Makefile" dir))
   (should (eq (my/ide-kind dir) 'make))
   (write-region "" nil (expand-file-name ".ccsproject" dir))
   (should (eq (my/ide-kind dir) 'ccs))))

(ert-deftest st-ide-plans ()
  "What b (build) and r (build and run) do for each kind of project."
  (dolist (f '(my/ide-c-out my/ide-gcc-command my/ide-compile-plan my/ide-run-plan))
    (st-load 'defun f))
  (cl-letf (((symbol-function 'my/repo-file) (lambda (_) "/repo/ide/ccs.sh")))
    (should (equal (my/ide-compile-plan "/p/" 'file "/p/src/reverse.c")
                   '("/p/src/" . "gcc -std=c11 -Wall -Wextra -g -o reverse.out reverse.c")))
    (should (equal (my/ide-run-plan "/p/" 'file "/p/src/reverse.c")
                   '("/p/src/" . "gcc -std=c11 -Wall -Wextra -g -o reverse.out reverse.c && ./reverse.out")))
    (should (equal (my/ide-compile-plan "/p/" 'make) '("/p/" . "make -k")))
    (should (equal (my/ide-run-plan "/p/" 'make) '("/p/" . "make run")))
    ;; TI's messages are relative to Debug/, so the build runs there.
    (should (equal (my/ide-compile-plan "/my proj/" 'ccs)
                   '("/my proj/Debug/" . "/repo/ide/ccs.sh build /my\\ proj")))
    (should (equal (cdr (my/ide-run-plan "/p/" 'ccs))
                   "/repo/ide/ccs.sh build /p && /repo/ide/ccs.sh load /p"))))

(ert-deftest st-ide-ti-errors ()
  "TI compiler messages become jumpable errors, warnings and notes."
  (require 'compile)
  (let ((entry (cdr (assq 'ti-cgt
                          (progn (eval (car (cl-remove-if-not
                                             (lambda (f) (equal (cadr f) ''compile))
                                             (st-find 'with-eval-after-load)))
                                       t)
                                 compilation-error-regexp-alist-alist)))))
    (should entry)
    (dolist (case '(("\"../src/main.c\", line 12: error #20: identifier \"x\" is undefined"
                     "../src/main.c" "12" nil nil)
                    ("\"/p/inc/Dev.h\", line 117: fatal error #1965: cannot open source file"
                     "/p/inc/Dev.h" "117" nil nil)
                    ("\"../a.c\", line 3: warning #179-D: variable \"y\" was declared but never referenced"
                     "../a.c" "3" "warning" nil)
                    ("\"../a.h\", line 74: remark #230-D: trailing comma is nonstandard"
                     "../a.h" "74" nil "remark")))
      (should (string-match (car entry) (car case)))
      (should (equal (match-string 1 (car case)) (nth 1 case)))
      (should (equal (match-string 2 (car case)) (nth 2 case)))
      (should (equal (match-string 3 (car case)) (nth 3 case)))
      (should (equal (match-string 4 (car case)) (nth 4 case))))))

(ert-deftest st-ide-conflicts ()
  "git's list of conflicted files; this buffer's file when it's one of them."
  (dolist (f '(my/ide-conflicted-files my/ide-conflict-file))
    (st-load 'defun f))
  (st-in-temp-dir
   (let ((default-directory dir)
         (process-environment (append '("GIT_AUTHOR_NAME=t" "GIT_AUTHOR_EMAIL=t@t"
                                        "GIT_COMMITTER_NAME=t" "GIT_COMMITTER_EMAIL=t@t"
                                        "GIT_CONFIG_GLOBAL=/dev/null")
                                      process-environment)))
     (cl-flet ((git (&rest args) (should (eql 0 (apply #'call-process "git" nil nil nil args))))
               (put (name text) (write-region text nil (expand-file-name name dir))))
       (git "init" "-q" "-b" "main")
       (put "a.c" "one\n") (put "b.c" "b\n")
       (git "add" ".") (git "commit" "-qm" "base")
       (should-error (my/ide-conflict-file dir) :type 'user-error)  ; none yet
       (git "checkout" "-qb" "side") (put "a.c" "side\n") (git "commit" "-qam" "side")
       (git "checkout" "-q" "main") (put "a.c" "main\n") (git "commit" "-qam" "main")
       (call-process "git" nil nil nil "merge" "-q" "side")
       (should (equal (my/ide-conflicted-files dir) '("a.c")))
       (with-temp-buffer
         (setq buffer-file-name (expand-file-name "a.c" dir))
         (should (equal (my/ide-conflict-file dir) (expand-file-name "a.c" dir))))
       (with-temp-buffer
         (setq buffer-file-name (expand-file-name "b.c" dir))
         (cl-letf (((symbol-function 'completing-read)
                    (lambda (_p files &rest _) (car files))))
           (should (equal (my/ide-conflict-file dir) (expand-file-name "a.c" dir)))))))))

(ert-deftest st-ide-merge-done ()
  "After the merge: FILE.ORIG goes only when no conflict is left; the file
is back in the editor."
  (dolist (f '(my/ide-role-window my/ide-merge-done))
    (st-load 'defun f))
  (st-in-temp-dir
   (let ((file (expand-file-name "m.c" dir))
         (orig (expand-file-name "m.c.ORIG" dir)))
     (delete-other-windows)
     (set-window-parameter (selected-window) 'my/role 'editor)
     (unwind-protect
         (progn
           (write-region "<<<<<<< HEAD\na\n=======\nb\n>>>>>>> side\n" nil file)
           (write-region "x" nil orig)
           (set-frame-parameter nil 'my/ide-merging file)
           (my/ide-merge-done)
           (should (file-exists-p orig))              ; still conflicted
           (kill-buffer (get-file-buffer file))
           (write-region "b\n" nil file)
           (set-frame-parameter nil 'my/ide-merging file)
           (my/ide-merge-done)
           (should-not (file-exists-p orig))
           (should (equal (buffer-file-name (window-buffer (selected-window))) file))
           (should-not (frame-parameter nil 'my/ide-merging)))
       (set-window-parameter (selected-window) 'my/role nil)
       (when-let ((b (get-file-buffer file))) (kill-buffer b))))))

(ert-deftest st-ide-ocr-hint ()
  "Without tesseract, OCR says how to install it."
  (st-load 'defun 'my/ide-ocr)
  (cl-letf (((symbol-function 'executable-find) #'ignore))
    (should (string-match-p "apt install tesseract-ocr"
                            (cadr (should-error (my/ide-ocr "/x.png") :type 'user-error))))))

;;; test_spacemacs.el ends here
