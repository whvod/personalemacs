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

(defun st-only-window ()
  "One window left in the frame: side windows (tabs, panes) go too."
  (select-window (or (cl-find-if (lambda (w) (not (window-parameter w 'window-side)))
                                 (window-list nil 'nomini))
                     (selected-window)))
  (let ((ignore-window-parameters t))
    (delete-other-windows)))

(defun st-load-tabs ()
  "The hidden panes' tabs, from .spacemacs."
  (st-load 'defconst 'my/ide-tab-columns)
  (st-load 'defconst 'my/ide-tab-open-columns)
  (st-load 'defface 'my/ide-tab)
  (st-load 'defvar 'my/ide-tab-map)
  (dolist (f '(my/ide-tab-buffer my/ide-tab-window my/ide-tab-show my/ide-tab-hide
               my/ide-tab-open my/ide-tab-click my/ide-ai-name my/ide-layout-kind))
    (st-load 'defun f)))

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
                  my/ide-run-line my/ide-term-drop-scrollback
                  my/ide-debug my/ide-debug-start my/ide-display-in-editor
                  my/ide-display-debug-io my/ide-debug-io-close
                  my/ide-display-debug-pane my/ide-gdb-show-locals
                  my/ide-gdb-display-buffer my/ide-gdb-source-window
                  my/ide-ccs-window my/ide-merge my/ide-merge-claude
                  my/ide-paste-image my/ide-ocr-to-clipboard my/ide-grab-image
                  my/ide-forget-layout my/ide-fresh-workspace my/ide-explorer-width
                  my/ide-merge-done my/ide-lsp-folder
                  my/ide-pane-hide my/ide-explorer-window my/ide-explorer-toggle
                  my/ide-open-file my/explorer-click my/ide-snap-watch
                  my/ide-snap-check my/ide-snap my/ide-pane-items my/ide-pane-menu
                  my/ide-context-menu my/merge-sides my/merge-file-commit
                  my/merge-pane-label my/merge-progress my/merge-labels
                  my/merge-labels-off my/merge-pattern-ok-p my/merge-fix-markers
                  my/ide-ai-width my/ide-ai-side-window my/ide-ai-wider
                  my/merge-faces my/merge-control-window my/merge-explorer-toggle
                  my/merge-keys my/merge-brief-help my/merge-clear-the-way
                  my/ide-tab-buffer my/ide-tab-window my/ide-tab-show my/ide-tab-hide
                  my/ide-tab-open my/ide-tab-click my/ide-layout-kind my/ide-reset-layout
                  my/merge-reset-layout my/merge-show-panes my/merge-start-layout
                  my/ide-reset-ide-layout my/ide-zen-build my/ide-zen-toggle
                  my/claude-classic-mode my/claude-scroll-bar
                  my/merge-button my/merge-choose my/merge-click my/merge-status
                  my/merge-bar my/merge-buttons-refresh my/merge-nav
                  my/view-frame my/git-view-parse my/git-view-runs my/git-view-blame
                  my/git-view-unpushed my/git-view-where my/git-view-file-wheres
                  my/git-view-pill my/git-view-where-pills my/git-view-status
                  my/git-view-path my/git-view-counts my/git-view-button
                  my/git-view-rev-label my/git-view-summary my/git-view-file-bar
                  my/git-view-hunk-bar my/git-view-gutter my/git-view-faces
                  my/git-view-dress my/git-view-toggle-raw my/git-view-file-at-point
                  my/git-view-visit my/git-view-rev-buffer my/git-view-side-by-side
                  my/merge-in-frame my/merge-diff-counts my/merge-commits my/merge-count
                  my/merge-numstat my/merge-github-line my/merge-analysis-commit-lines
                  my/merge-where-counts my/merge-analysis-text my/merge-analysis-live
                  my/merge-analysis-window my/merge-analysis-show my/merge-analysis-start
                  my/merge-analysis-toggle my/merge-analysis-refresh my/merge-analysis-off
                  my/drag-line-keep-going my/process-resize-after-drag
                  my/process-resize-after-drop my/claude-mode-line my/gc-when-idle
                  my/qutebrowser-edit-setup))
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
    (should (member '(eat-mode-hook . my/eat-setup) hooks))
    (should (member '(eat-mode-hook . my/claude-scroll-bar) hooks)))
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

(defun st-load-git-view ()
  "The git views' functions, from .spacemacs."
  (dolist (head '(defvar-local defconst defface))
    (dolist (form (st-find head))
      (when (string-match-p "\\`my/git-view" (symbol-name (cadr form)))
        (eval form t))))
  (dolist (form (st-find 'defun))
    (when (string-match-p "\\`my/\\(git-view\\|view-frame\\)" (symbol-name (cadr form)))
      (eval form t)))
  (dolist (f '(my/git-lines my/merge-button my/merge-tag my/ml-text))
    (st-load 'defun f)))

(defmacro st-with-git (&rest body)
  "BODY in a fresh folder `dir', with `git' (must succeed) and `put' (write
a file) at hand, and git's settings kept out of the way."
  `(st-in-temp-dir
    (let ((default-directory dir)
          (process-environment (append '("GIT_AUTHOR_NAME=Ada" "GIT_AUTHOR_EMAIL=ada@x"
                                         "GIT_COMMITTER_NAME=Ada" "GIT_COMMITTER_EMAIL=ada@x"
                                         "GIT_CONFIG_GLOBAL=/dev/null")
                                       process-environment)))
      (cl-flet ((git (&rest args) (should (eql 0 (apply #'call-process "git" nil nil nil args))))
                (put (name text) (write-region text nil (expand-file-name name dir))))
        ,@body))))

(ert-deftest st-git-view-parse ()
  "A diff's files: added, deleted, renamed, binary, changed; their lines."
  (st-load-git-view)
  (with-temp-buffer
    (insert "# git x\n#\n"
            "diff --git a/m.c b/m.c\nindex 1..2 100644\n--- a/m.c\n+++ b/m.c\n"
            "@@ -1,3 +1,4 @@ int main()\n a\n-b\n+B\n+C\n c\n"
            "@@ -10,2 +11,1 @@\n x\n-y\n\\ No newline at end of file\n"
            "diff --git a/n.txt b/n.txt\nnew file mode 100644\n--- /dev/null\n+++ b/n.txt\n"
            "@@ -0,0 +1 @@\n+new\n"
            "diff --git a/d.txt b/d.txt\ndeleted file mode 100644\n--- a/d.txt\n+++ /dev/null\n"
            "@@ -1 +0,0 @@\n-gone\n"
            "diff --git a/old.h b/new.h\nsimilarity index 100%\nrename from old.h\nrename to new.h\n"
            "diff --git a/p.png b/p.png\nBinary files a/p.png and b/p.png differ\n")
    (let ((files (my/git-view-parse)))
      (should (equal (mapcar (lambda (f) (plist-get f :status)) files) '("M" "A" "D" "R" "B")))
      (let* ((m (car files)) (hunks (plist-get m :hunks)))
        (should (= 2 (length hunks)))
        (should (equal (plist-get (car hunks) :added) '(2 3)))
        (should (equal (plist-get (car hunks) :func) "int main()"))
        (should (= 1 (plist-get (cadr hunks) :new-len)))
        (should (equal (list (plist-get m :plus) (plist-get m :minus)) '(2 2)))
        (should (equal (buffer-substring (plist-get m :beg) (plist-get m :head-end))
                       "diff --git a/m.c b/m.c\nindex 1..2 100644\n--- a/m.c\n+++ b/m.c\n")))
      (should (equal (my/git-view-path (nth 3 files)) "old.h → new.h"))
      ;; No change in it: its header runs to the next file.
      (should (equal (buffer-substring (plist-get (nth 3 files) :beg) (plist-get (nth 3 files) :head-end))
                     "diff --git a/old.h b/new.h\nsimilarity index 100%\nrename from old.h\nrename to new.h\n"))
      (should (= (plist-get (nth 4 files) :head-end) (point-max)))))
  (should (equal (my/git-view-runs '(1 2 3 7 9 10)) '((1 . 3) (7 . 7) (9 . 10)))))

(ert-deftest st-git-view-says-where-lines-stand ()
  "git unpushed's view: each added line on GitHub, committed but not
pushed, or not committed; the bars and summary say so; r shows the raw diff."
  (st-load-git-view)
  (st-with-git
   (call-process "git" nil nil nil "init" "-q" "--bare" "hub.git")
   (make-directory "w")
   (let ((default-directory (expand-file-name "w/" dir)))
     (git "init" "-q" "-b" "main") (git "remote" "add" "origin" "../hub.git")
     (put "w/a.c" "1\n2\n3\n4\n5\n6\n7\n8\n9\n") (git "add" ".") (git "commit" "-qm" "base")
     (git "push" "-q" "-u" "origin" "main")
     (put "w/a.c" "1\n2\n3\n4\nfive\n6\n7\n8\n9\n") (git "commit" "-qam" "five, not pushed")
     (put "w/a.c" "1\n2\n3\n4\nfive\n6\n7\n8\nnine\n")   ; not committed
     (let ((diff (make-temp-file "gv-" nil ".diff"))
           (default-directory (expand-file-name "w/" dir))
           keys)
       (with-temp-file diff
         (insert "# git unpushed\n")
         (call-process "git" nil t nil "diff" "origin/main"))
       (unwind-protect
           (cl-letf (((symbol-function 'evil-local-set-key)
                      (lambda (_s key cmd) (push (cons key cmd) keys)))
                     ((symbol-function 'select-frame-set-input-focus) #'ignore))
             (my/git-view-open diff default-directory
                               (list :name "unpushed" :range "origin/main..HEAD" :new "worktree"
                                     :base (car (my/git-lines default-directory "rev-parse" "origin/main"))
                                     :x ""))
             (should-not (plist-member my/git-view-info :x)) ; view.sh's "" dropped
             (should (eq (alist-get "s" keys nil nil #'equal) 'my/git-view-side-by-side))
             (should (eq (alist-get "r" keys nil nil #'equal) 'my/git-view-toggle-raw))
             (let* ((file (car my/git-view-files))
                    (lines (plist-get file :lines)))
               (should (eq (car (gethash 5 lines)) 'unpushed))
               (should (equal (nth 2 (gethash 5 lines)) "five, not pushed"))
               (should (eq (car (gethash 9 lines)) 'edit))
               (should (equal (mapcar #'car (plist-get file :wheres)) '(unpushed edit))))
             (let ((shown (mapconcat (lambda (o) (or (overlay-get o 'display) "")) my/git-view-overlays "")))
               (should (string-match-p "before  origin/main @ .*(on GitHub)" shown))
               (should (string-match-p "↑ not pushed .*five, not pushed" shown))
               (should (string-match-p "✎ not committed" shown))
               (should (string-match-p "⇄ Side by side" shown)))
             (should (> left-margin-width 0))
             (should header-line-format)
             (my/git-view-toggle-raw)
             (should-not my/git-view-overlays)
             (should (= left-margin-width 0))
             (my/git-view-toggle-raw)
             (should my/git-view-overlays)
             (kill-buffer))
         (delete-file diff))))))

(ert-deftest st-git-view-pushed-and-local ()
  "A commit GitHub has is `pushed'; with no remote at all, `local'."
  (st-load-git-view)
  (should (eq (my/git-view-where "0000000000000000000000000000000000000000" :no-remote) 'edit))
  (should (eq (my/git-view-where "abc" :no-remote) 'local))
  (let ((set (make-hash-table :test #'equal)))
    (puthash "abc" t set)
    (should (eq (my/git-view-where "abc" set) 'unpushed))
    (should (eq (my/git-view-where "def" set) 'pushed))))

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
  (st-only-window)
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
  (st-only-window)
  (should-error (my/window-layout-toggle) :type 'user-error)
  (split-window nil nil 'right)
  (split-window nil nil 'below)
  (should-error (my/window-layout-toggle) :type 'user-error)
  (st-only-window))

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
    (st-only-window)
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
      (st-only-window)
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
  (dolist (f '(my/ide-ai-window my/ide-role-window my/ide-ai-toggle my/ide-ai-show
               my/ide-pane-hide my/ide-ai-width my/merge-control-window))
    (st-load 'defun f))
  (st-load-tabs)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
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
          (let ((tab (my/ide-tab-window 'ai)))    ; its tab, on the right edge
            (should tab)
            (should (eq (window-parameter tab 'window-side) 'right))
            (should (= (window-total-width tab) my/ide-tab-columns)))
          (my/ide-ai-toggle)
          (should-not (my/ide-tab-window 'ai))    ; the pane took its place
          (should (= asked 0))
          (should (eq (window-buffer (my/ide-ai-window)) chat)))
      (set-frame-parameter nil 'my/ide-ai nil)
      (st-only-window)
      (set-window-parameter (selected-window) 'my/role nil)
      (kill-buffer chat))))

(ert-deftest st-ide-ai-pane-not-opened-on-error ()
  "If the AI can't start (say Copilot isn't installed), no empty pane is left."
  (dolist (f '(my/ide-ai-window my/ide-ai-show my/ide-ai-width my/merge-control-window))
    (st-load 'defun f))
  (st-load-tabs)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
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
                    ("aip" . my/ide-paste-image) ("aio" . my/ide-ocr-to-clipboard)
                    ("aie" . my/ide-explorer-toggle) ("aiw" . my/ide-ai-wider)
                    ("ail" . my/ide-reset-layout) ("aiz" . my/ide-zen-toggle)))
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
  (dolist (f '(my/ide-c-out my/ide-gcc-command my/ide-compile-plan my/ide-run-plan
               my/ide-run-line))
    (st-load 'defun f))
  (cl-letf (((symbol-function 'my/repo-file) (lambda (_) "/repo/ide/ccs.sh")))
    (should (equal (my/ide-compile-plan "/p/" 'file "/p/src/reverse.c")
                   '("/p/src/" . "gcc -std=c11 -Wall -Wextra -g -o reverse.out reverse.c")))
    (should (equal (my/ide-run-plan "/p/" 'file "/p/src/reverse.c")
                   '("/p/src/" . "gcc -std=c11 -Wall -Wextra -g -o reverse.out reverse.c && ./reverse.out")))
    (should (equal (my/ide-compile-plan "/p/" 'make) '("/p/" . "make -k")))
    (should (equal (my/ide-run-plan "/p/" 'make) '("/p/" . "make run")))
    ;; In a C file, that file: the Makefile picks it with FILE.
    (should (equal (my/ide-run-plan "/p/" 'make "/p/src/ring buf.c")
                   '("/p/" . "make run FILE=src/ring\\ buf.c")))
    (should (equal (my/ide-run-plan "/p/" 'make "/p/notes.md") '("/p/" . "make run")))
    ;; r clears the screen first (and drops the scrollback), so only this
    ;; run shows. Not ESC c: term.el then lost output after a long line.
    (should (equal (my/ide-run-line '("/my proj/" . "make run"))
                   "clear && cd /my\\ proj/ && make run\n"))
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
     (st-only-window)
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

;; Stubs standing in for lsp-mode's session, for the test below.
(cl-defstruct st-lsp-session folders blocklist)

(ert-deftest st-ide-lsp-folder ()
  "The IDE tells lsp about its folder once, so clangd doesn't stop to ask;
a folder you told lsp to ignore stays ignored."
  (st-load 'defun 'my/ide-lsp-folder)
  (let ((session (make-st-lsp-session :folders '("/known") :blocklist '("/ignored")))
        (added nil))
    (cl-letf (((symbol-function 'require) (lambda (&rest _) t))
              ((symbol-function 'lsp-session) (lambda () session))
              ((symbol-function 'lsp-session-folders) #'st-lsp-session-folders)
              ((symbol-function 'lsp-session-folders-blocklist) #'st-lsp-session-blocklist)
              ((symbol-function 'lsp-workspace-folders-add) (lambda (d) (push d added))))
      (my/ide-lsp-folder "/new/proj/")
      (my/ide-lsp-folder "/known/")
      (my/ide-lsp-folder "/ignored")
      (should (equal added '("/new/proj"))))))

;;; ide-mode: the mouse on the panes

(defvar treemacs-width)                 ; treemacs's, set below

(ert-deftest st-ide-snap-closes-narrow-panes ()
  "After a drag, a pane left narrower than the limit snaps shut (AI pane and
explorer), a wider one stays, and the cursor lands in the editor."
  (dolist (f '(my/ide-ai-window my/ide-role-window my/ide-pane-hide my/ide-snap
               my/merge-control-window))
    (st-load 'defun f))
  (st-load-tabs)
  (st-load 'defconst 'my/ide-snap-columns)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
  (let ((editor (selected-window))
        (treemacs-width 25)
        (explorer nil))
    (set-window-parameter editor 'my/role 'editor)
    (unwind-protect
        (cl-letf (((symbol-function 'my/ide-explorer-window) (lambda () explorer)))
          (let ((pane (split-window editor -40 'right)))
            (set-window-parameter pane 'my/role 'ide-ai)
            (select-window pane)
            (my/ide-snap)
            (should (window-live-p pane))                 ; 40 columns: stays
            (window-resize pane (- 12 (window-total-width pane)) t)
            (should (< (window-total-width pane) my/ide-snap-columns))
            (my/ide-snap)
            (should-not (window-live-p pane))
            (should (eq (selected-window) editor)))
          (setq explorer (split-window editor -12 'left))
          (my/ide-snap)
          (should-not (window-live-p explorer))
          (should (eql (frame-parameter nil 'spacemacs-treemacs-preserved-width) 25)))
      (set-frame-parameter nil 'spacemacs-treemacs-preserved-width nil)
      (st-only-window)
      (set-window-parameter (selected-window) 'my/role nil))))

(ert-deftest st-ide-snap-waits-for-the-drop ()
  "Nothing snaps while the edge is still held; once it's let go, it's checked once."
  (dolist (f '(my/ide-snap-watch my/ide-snap-check))
    (st-load 'defun f))
  (st-load 'defvar 'my/ide-snap-timer)
  (let ((snapped 0) (resized 0))
    (cl-letf (((symbol-function 'my/ide-snap) (lambda () (cl-incf snapped)))
              ((symbol-function 'my/process-resize-after-drop) (lambda () (cl-incf resized))))
      (let ((track-mouse nil))
        (my/ide-snap-watch (selected-frame)))
      (should-not my/ide-snap-timer)              ; not a drag: nothing to do
      (let ((track-mouse 'dragging))
        (my/ide-snap-watch (selected-frame))
        (should my/ide-snap-timer)
        (my/ide-snap-check (selected-frame) (float-time))
        (should (= snapped 0)))
      (let ((track-mouse nil))
        (my/ide-snap-check (selected-frame) (float-time)))
      (should (= snapped 1))
      (should (= resized 1))                      ; terminals sized at the drop
      (should-not my/ide-snap-timer))))

(ert-deftest st-explorer-click-opens-files-and-folders ()
  "One click: a file opens in the editor, a folder opens or closes."
  (st-load 'defun 'my/explorer-click)
  (st-in-temp-dir
   (let ((file (expand-file-name "a.txt" dir))
         (event (list 'mouse-1 (list (selected-window) 1 '(0 . 0) 0)))
         path opened toggled)
     (write-region "x" nil file)
     (cl-letf (((symbol-function 'treemacs-current-button) (lambda () 'btn))
               ((symbol-function 'treemacs-button-get) (lambda (_b _k) path))
               ((symbol-function 'my/ide-open-file) (lambda (f) (setq opened f)))
               ((symbol-function 'treemacs-TAB-action) (lambda (&rest _) (setq toggled t))))
       (setq path file)
       (my/explorer-click event)
       (should (equal opened file))
       (should-not toggled)
       (setq path dir opened nil)
       (my/explorer-click event)
       (should toggled)
       (should-not opened)))))

(ert-deftest st-ide-open-file-goes-to-the-editor ()
  "A file from the explorer opens in the editor pane, whichever window you're in."
  (dolist (f '(my/ide-role-window my/ide-open-file))
    (st-load 'defun f))
  (st-in-temp-dir
   (let ((file (expand-file-name "a.txt" dir)))
     (write-region "x" nil file)
     (st-only-window)
     (let* ((editor (selected-window))
            (other (split-window editor nil 'right)))
       (set-window-parameter editor 'my/role 'editor)
       (unwind-protect
           (progn
             (select-window other)
             (my/ide-open-file file)
             (should (eq (selected-window) editor))
             (should (equal (buffer-file-name (window-buffer editor)) file)))
         (when (get-file-buffer file) (kill-buffer (get-file-buffer file)))
         (st-only-window)
         (set-window-parameter (selected-window) 'my/role nil))))))

(ert-deftest st-ide-pane-menus ()
  "Right-click menus say Show or Hide for each pane; the mouse is bound."
  (dolist (f '(my/ide-pane-items my/ide-ai-name my/ide-context-menu
               my/ide-layout-kind my/merge-control-window))
    (st-load 'defun f))
  (cl-letf (((symbol-function 'my/ide-ai-window) (lambda () t))
            ((symbol-function 'my/ide-explorer-window) #'ignore))
    (should (equal (my/ide-pane-items)
                   '(("Hide Claude" . my/ide-ai-toggle)
                     ("Claude wider / narrower" . my/ide-ai-wider)
                     ("Show explorer" . my/ide-explorer-toggle))))
    (let ((menu (my/ide-context-menu (make-sparse-keymap) nil)))
      (should (equal (cadr (alist-get 'my/ide-ai-toggle (cdr menu))) "Hide Claude"))
      (should (equal (cadr (alist-get 'my/ide-explorer-toggle (cdr menu))) "Show explorer")))
    (cl-letf (((symbol-function 'my/ide-layout-kind) (lambda () 'merge)))
      (should (equal (car (last (my/ide-pane-items)))
                     '("Reset layout" . my/ide-reset-layout)))))
  (let ((keys (mapcar #'cdr (st-find 'global-set-key))))
    (dolist (k '([mode-line mouse-3] [vertical-line mouse-3] [right-divider mouse-3]))
      (should (member (list k '#'my/ide-pane-menu) keys))))
  (let ((hooks (mapcar (lambda (f) (list (st-unquote (nth 1 f)) (st-unquote (nth 2 f))))
                       (st-find 'add-hook))))
    (dolist (h '((window-size-change-functions my/ide-snap-watch)
                 (context-menu-functions my/ide-context-menu)
                 (ediff-startup-hook my/merge-labels)
                 (ediff-cleanup-hook my/merge-labels-off)
                 (ediff-startup-hook my/merge-fix-markers)
                 (ediff-keymap-setup-hook my/merge-keys)
                 (ediff-before-setup-windows-hook my/merge-clear-the-way)
                 (ediff-startup-hook my/merge-start-layout)
                 (spacemacs-post-theme-change-hook my/merge-faces)))
      (should (member h hooks))))
  (should (cl-find-if (lambda (f) (equal (cdr f) '(treemacs-mode-map [mouse-1] #'my/explorer-click)))
                      (st-find 'define-key))))

(ert-deftest st-merge-labels-say-who-and-what ()
  "The merge panes: branch names from git, the file's last commit on each
side (author, subject), and a % in a subject shows as itself."
  (dolist (f '(my/git-lines my/merge-sides my/merge-file-commit my/ml-text
               my/merge-tag my/merge-pane-label))
    (st-load 'defun f))
  (st-in-temp-dir
   (let ((default-directory dir)
         (process-environment (append '("GIT_AUTHOR_NAME=Ada" "GIT_AUTHOR_EMAIL=ada@x"
                                        "GIT_COMMITTER_NAME=Ada" "GIT_COMMITTER_EMAIL=ada@x"
                                        "GIT_CONFIG_GLOBAL=/dev/null")
                                      process-environment)))
     (cl-flet ((git (&rest args) (should (eql 0 (apply #'call-process "git" nil nil nil args))))
               (put (name text) (write-region text nil (expand-file-name name dir))))
       (git "init" "-q" "-b" "main")
       (put "u.h" "9600\n") (git "add" ".") (git "commit" "-qm" "base")
       (should-not (my/merge-sides dir))                   ; nothing merging
       (git "checkout" "-qb" "old-board") (put "u.h" "57600\n")
       (git "commit" "-qam" "old board: 57600 baud")
       (git "checkout" "-q" "main") (put "u.h" "115200\n")
       (git "commit" "-qam" "logger: 100% faster")
       (call-process "git" nil nil nil "merge" "-q" "old-board")
       (let* ((sides (my/merge-sides dir))
              (theirs (my/merge-file-commit dir (plist-get sides :theirs) "u.h"))
              (label (my/merge-pane-label
                      "A" 'bold "CURRENT · yours (outgoing)" (plist-get sides :ours-name) "u.h"
                      (my/merge-file-commit dir (plist-get sides :ours) "u.h"))))
         (should (equal (plist-get sides :op) "merge"))
         (should (equal (plist-get sides :ours-name) "main"))
         (should (equal (plist-get sides :theirs-name) "old-board"))
         (should (= 7 (length (plist-get sides :base-short))))
         (should (equal (nth 1 theirs) "Ada"))
         (should (equal (nth 5 theirs) "old board: 57600 baud"))
         ;; The header line reads %% as % (format-mode-line can't show it in batch).
         (should (string-match-p "CURRENT · yours (outgoing) │ main │ u\\.h │ Ada, .* logger: 100%% faster"
                                 label))
         (should (string-match-p "ada@x" (get-text-property 0 'help-echo label)))
         (should (string-match-p "100% faster" (get-text-property 0 'help-echo label))))))))

(ert-deftest st-merge-analysis ()
  "The merge's analysis: what comes into what, each side's commits pushed
or not, the ones that touch the file, and the warnings."
  (st-load-git-view)
  (dolist (form (st-find 'defun))
    (when (string-match-p "\\`my/merge-\\(analysis-text\\|commits\\|count\\|numstat\\|github-line\\|analysis-commit-lines\\|where-counts\\|sides\\)"
                          (symbol-name (cadr form)))
      (eval form t)))
  (st-load 'defface 'my/merge-analysis-head)
  (dolist (f '(my/ide-conflicted-files my/merge-pane-label))
    (st-load 'defun f))
  (st-with-git
   (call-process "git" nil nil nil "init" "-q" "--bare" "hub.git")
   (make-directory "w")
   (let ((default-directory (expand-file-name "w/" dir)))
     (git "init" "-q" "-b" "main") (git "remote" "add" "origin" "../hub.git")
     (put "w/u.h" "9600\n") (put "w/x.c" "x\n") (git "add" ".") (git "commit" "-qm" "base")
     (git "push" "-q" "-u" "origin" "main")
     (git "checkout" "-qb" "board")
     (put "w/u.h" "57600\n") (git "commit" "-qam" "board: 57600 baud")
     (git "push" "-q" "-u" "origin" "board")
     (put "w/x.c" "x2\n") (git "commit" "-qam" "board: x, only here")
     (git "checkout" "-q" "main")
     (put "w/u.h" "115200\n") (git "commit" "-qam" "logger: faster")
     (call-process "git" nil nil nil "merge" "-q" "board")
     (let* ((root default-directory)
            (text (my/merge-analysis-text root "u.h" (my/merge-sides root) '(1 1 0 0))))
       (should (string-match-p "git merge: bringing .*board" text))
       (should (string-match-p "into .*main, the branch you're on" text))
       (should (string-match-p "On GitHub as origin/main: 1 ahead (not pushed), 0 behind" text))
       (should (string-match-p "On GitHub as origin/board: 1 ahead (not pushed)" text))
       (should (string-match-p "↑ not pushed .* logger: faster .*◆ this file" text))
       (should (string-match-p "✓ on GitHub .* board: 57600 baud .*◆ this file" text))
       (should (string-match-p "↑ not pushed .* board: x, only here" text))
       (should-not (string-match-p "only here[^\n]*◆ this file" text))
       (should (string-match-p "▶ u\\.h  (this one)" text))
       (should (string-match-p "Merged cleanly, already staged: x\\.c" text))
       (should (string-match-p "1 conflict: both sides changed" text))
       (should (string-match-p "1 of board's commits isn't on GitHub" text))
       (should (string-match-p "git push puts 4 commits on origin/main: 3 commits from the two sides" text))))))

(ert-deftest st-merge-progress-counts-conflicts ()
  "The result's label counts the conflict markers left."
  (st-load 'defvar-local 'my/merge-control)
  (st-load 'defvar-local 'my/merge-conflicts)
  (st-load 'defun 'my/merge-progress)
  (with-temp-buffer
    (insert "<<<<<<< HEAD\na\n=======\nb\n>>>>>>> x\n")
    (should (equal (my/merge-progress) " │ 1 conflict left"))
    (erase-buffer)
    (insert "a\n")
    (should (equal (my/merge-progress) " │ no conflicts left"))))

;; Magit's pattern, as it reaches Ediff: quoted, so (format ...) is never run.
(ert-deftest st-merge-pattern-check ()
  "Magit's broken marker pattern is caught; git's and Ediff's own pass."
  (st-load 'defun 'my/merge-pattern-ok-p)
  (should-not (my/merge-pattern-ok-p
               '("<<<<<<< HEAD" A ,(format "||||||| %s" revC) Ancestor
                 "=======" B ,(format ">>>>>>> %s" revB))))
  (should (my/merge-pattern-ok-p
           '("<<<<<<< HEAD" A "||||||| 83a0237" Ancestor "=======" B ">>>>>>> old-board")))
  (should (my/merge-pattern-ok-p
           '("<<<<<<< variant A" A ">>>>>>> variant B" B
             "####### Ancestor" Ancestor "======= end")))
  (should-not (my/merge-pattern-ok-p '("<<<<<<<" A "=======" B))))

;;; ide-mode: a merge's panes and colours

(defvar ediff-merge-job)
(defvar ediff-mode-map)
(defvar ediff-brief-message-string)

(ert-deftest st-merge-claude-on-the-right ()
  "In a 3-way merge Claude opens down the whole right side, as a side
window that Ediff's `delete-other-windows' keeps; hiding it lands on the
control panel. C (wider) toggles 60% / 38%."
  (dolist (f '(my/ide-ai-window my/ide-role-window my/ide-ai-toggle my/ide-ai-show
               my/ide-pane-hide my/ide-ai-width my/ide-ai-side-window my/ide-ai-wider
               my/merge-control-window my/ide-ai-name))
    (st-load 'defun f))
  (st-load-tabs)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
  (set-frame-parameter nil 'my/ide-ai nil)
  (let ((chat (get-buffer-create "*claude-code[proj]*"))
        (control (get-buffer-create "*Ediff Control Panel*")))
    (unwind-protect
        (cl-letf (((symbol-function 'my/ide-root) (lambda () "/tmp/proj/"))
                  ((symbol-function 'my/ide-ai-check) #'ignore)
                  ((symbol-function 'my/claude-show-running)
                   (lambda (win _root) (set-window-buffer win chat) t)))
          ;; Ediff's merge layout: A | B over the result, the control panel below.
          (let* ((top (selected-window))
                 (panel (split-window top -4 'below))
                 (result (split-window top nil 'below)))
            (split-window top nil 'right)
            (set-window-buffer panel control)
            (with-current-buffer control
              (setq major-mode 'ediff-mode)
              (setq-local ediff-merge-job t))
            (select-window panel)
            (my/ide-ai-toggle)
            (let ((pane (my/ide-ai-window)))
              (should (eq (window-buffer pane) chat))
              (should (eq (window-parameter pane 'window-side) 'right))
              (should (= (window-total-height pane)    ; the whole height
                         (window-total-height (frame-root-window))))
              (should (= (window-total-width pane) (my/ide-ai-width nil)))
              ;; Ediff redrawing its panes (delete-other-windows) keeps it.
              (with-selected-window result (delete-other-windows))
              (should (eq (my/ide-ai-window) pane))
              (setq panel (split-window result -4 'below))
              (set-window-buffer panel control)
              (my/ide-ai-wider)
              (should (= (window-total-width pane) (my/ide-ai-width t)))
              (my/ide-ai-wider)
              (should (= (window-total-width pane) (my/ide-ai-width nil)))
              (select-window pane)
              (my/ide-ai-toggle)
              (should-not (my/ide-ai-window))
              (should (eq (selected-window) panel))
              (should (my/ide-tab-window 'ai)))))
      (set-frame-parameter nil 'my/ide-ai nil)
      (dolist (w (window-list nil 'nomini))
        (when (window-parameter w 'window-side) (delete-window w)))
      (st-only-window)
      (kill-buffer chat)
      (kill-buffer control))))

(ert-deftest st-merge-clears-the-way ()
  "Before Ediff's layout: a plain window that claude-code-ide marked to
survive `delete-other-windows' loses the mark; side windows keep it; the
cursor leaves a side window."
  (st-load 'defun 'my/merge-clear-the-way)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
  (let* ((editor (selected-window))
         (side (display-buffer-in-side-window
                (get-buffer-create " *side*")
                '((side . right) (window-parameters . ((no-delete-other-windows . t)))))))
    (unwind-protect
        (progn
          (set-window-parameter editor 'no-delete-other-windows t)
          (select-window side)
          (my/merge-clear-the-way)
          (should-not (window-parameter editor 'no-delete-other-windows))
          (should (window-parameter side 'no-delete-other-windows))
          (should (eq (selected-window) editor))
          (split-window editor nil 'below)
          (delete-other-windows)                    ; what Ediff does first
          (should (window-live-p side))
          (should (= 2 (length (window-list nil 'nomini)))))
      (delete-window side)
      (kill-buffer " *side*"))))

(ert-deftest st-ide-tabs-bring-panes-back ()
  "A hidden explorer leaves a tab on the left; dragged out past the limit
and let go, or clicked, it opens the explorer. Narrower, nothing happens."
  (dolist (f '(my/ide-ai-window my/ide-role-window my/ide-pane-hide my/ide-snap
               my/merge-control-window))
    (st-load 'defun f))
  (st-load-tabs)
  (st-load 'defconst 'my/ide-snap-columns)
  (set-frame-size (selected-frame) 200 50)
  (st-only-window)
  (let ((editor (selected-window))
        (explorer nil)
        (opened nil))
    (unwind-protect
        (cl-letf (((symbol-function 'my/ide-explorer-window) (lambda () explorer))
                  ((symbol-function 'my/ide-explorer-toggle)
                   (lambda () (push 'explorer opened))))
          (setq explorer (split-window editor 25 'left))
          (my/ide-pane-hide explorer)
          (setq explorer nil)
          (let ((tab (my/ide-tab-window 'explorer)))
            (should tab)
            (should (eq (window-parameter tab 'window-side) 'left))
            (should (= (window-total-width tab) my/ide-tab-columns))
            (should (string-match-p "F\n i\n l\n e\n s" (with-current-buffer (window-buffer tab)
                                              (buffer-string))))
            (should (eq (lookup-key (with-current-buffer (window-buffer tab) (current-local-map))
                                    [mouse-1])
                        'my/ide-tab-click))
            ;; Ediff's delete-other-windows keeps it.
            (with-selected-window editor (delete-other-windows))
            (should (window-live-p tab))
            (window-resize tab 2 t)               ; dragged a little: nothing
            (my/ide-snap)
            (should-not opened)
            (window-resize tab (- my/ide-tab-open-columns (window-total-width tab)) t)
            (my/ide-snap)                          ; dragged out: the explorer
            (should (equal opened '(explorer)))
            (should-not (my/ide-tab-window 'explorer))
            (my/ide-tab-show 'explorer)            ; and a click does the same
            (my/ide-tab-click `(mouse-1 (,(my/ide-tab-window 'explorer) 1 (0 . 0) 0)))
            (should (equal opened '(explorer explorer)))))
      (st-only-window))))

(ert-deftest st-ide-reset-layout-per-window ()
  "SPC a i l: the merge's layout in a merge, the IDE's in the IDE, else a hint."
  (dolist (f '(my/ide-reset-layout my/ide-layout-kind))
    (st-load 'defun f))
  (let (done)
    (cl-letf (((symbol-function 'my/merge-reset-layout) (lambda () (push 'merge done)))
              ((symbol-function 'my/ide-reset-ide-layout) (lambda () (push 'ide done)))
              ((symbol-function 'my/merge-control-window) (lambda () nil)))
      (unwind-protect
          (progn
            (should-error (my/ide-reset-layout) :type 'user-error)
            (set-frame-parameter nil 'my/ide "/tmp/proj/")
            (my/ide-reset-layout)
            (should (equal done '(ide)))
            (cl-letf (((symbol-function 'my/merge-control-window) (lambda () (selected-window))))
              (my/ide-reset-layout))
            (should (equal done '(merge ide))))
        (set-frame-parameter nil 'my/ide nil)))))

;; Zen: the code on the left, the output terminal on the right, the
;; explorer and the AI pane as tabs.
(ert-deftest st-ide-zen-build ()
  "SPC a i z: editor left, terminal right (40%), a tab on each edge."
  (st-load-tabs)
  (st-load 'defconst 'my/ide-zen-output-share)
  (st-load 'defun 'my/ide-zen-build)
  (st-load 'defun 'my/ide-role-window)
  (let ((file (make-temp-file "st-zen" nil ".c")))
    (cl-letf (((symbol-function 'my/ide-terminal)
               (lambda (_root) (switch-to-buffer (get-buffer-create "*st-term*")))))
      (unwind-protect
          (progn
            (st-only-window)
            (my/ide-zen-build "/tmp/" file)
            (let ((editor (my/ide-role-window 'editor))
                  (term (my/ide-role-window 'terminal)))
              (should (and editor term))
              (should (eq (selected-window) editor))
              (should (equal (buffer-file-name (window-buffer editor)) file))
              (should (equal (buffer-name (window-buffer term)) "*st-term*"))
              ;; Side by side, the output on the right, the same height.
              (should (< (window-left-column editor) (window-left-column term)))
              (should (= (window-top-line editor) (window-top-line term)))
              (should (window-dedicated-p term))
              (should (< (window-total-width term) (window-total-width editor))))
            (should (my/ide-tab-window 'explorer))
            (should (my/ide-tab-window 'ai)))
        (when (get-file-buffer file) (kill-buffer (get-file-buffer file)))
        (when (get-buffer "*st-term*") (kill-buffer "*st-term*"))
        (delete-file file)
        (st-only-window)
        (set-window-parameter (selected-window) 'my/role nil)))))

(ert-deftest st-ide-zen-ai-tab-stays-on-the-edge ()
  "In zen, showing then hiding the AI pane puts its tab back on the right
edge, not between the editor and the output (twice, so nothing drifts)."
  (st-load-tabs)
  (st-load 'defconst 'my/ide-zen-output-share)
  (dolist (f '(my/ide-zen-build my/ide-role-window my/ide-ai-window my/ide-ai-width
               my/ide-ai-show my/ide-pane-hide my/ide-ai-toggle my/ide-explorer-window))
    (st-load 'defun f))
  (cl-letf (((symbol-function 'my/ide-terminal)
             (lambda (_root) (switch-to-buffer (get-buffer-create "*st-term*"))))
            ((symbol-function 'my/ide-root) (lambda () "/tmp/"))
            ((symbol-function 'my/ide-ai-check) #'ignore)
            ((symbol-function 'my/merge-control-window) #'ignore)
            ((symbol-function 'my/claude-show-running)
             (lambda (win _root) (set-window-buffer win (get-buffer-create "*st-ai*")) t)))
    (unwind-protect
        (progn
          (st-only-window)
          (my/ide-zen-build "/tmp/" nil)
          (let ((editor-width (window-total-width (my/ide-role-window 'editor))))
            (dotimes (_ 2)
              (my/ide-tab-open 'ai)
              (should (my/ide-ai-window))
              (my/ide-ai-toggle)
              (should-not (my/ide-ai-window))
              (let ((tab (my/ide-tab-window 'ai))
                    (term (my/ide-role-window 'terminal)))
                (should tab)
                (should (> (window-left-column tab) (window-left-column term)))
                (should (= (window-total-width (my/ide-role-window 'editor))
                           editor-width))))))
      (dolist (b '("*st-term*" "*st-ai*"))
        (when (get-buffer b) (kill-buffer b)))
      (st-only-window)
      (set-window-parameter (selected-window) 'my/role nil))))

(ert-deftest st-terminal-size-ignores-hidden-frame ()
  "Terminals size to their windows on the selected frame (a small copy on
another frame doesn't shrink the IDE pane); the server's hidden first frame
doesn't count, unless it's the only place the terminal shows."
  (st-load 'defun 'my/process-window-size)
  (should (member '(setq window-adjust-process-window-size-function #'my/process-window-size)
                  (st-find 'setq)))
  ;; Each fake window is its own frame and terminal; `hidden' is on the initial one.
  (cl-letf (((symbol-function 'window-frame) #'identity)
            ((symbol-function 'frame-terminal) #'identity)
            ((symbol-function 'terminal-name)
             (lambda (term) (if (eq term 'hidden) "initial_terminal" "x")))
            ((symbol-function 'selected-frame) (lambda () 'pane))
            ((symbol-function 'window-adjust-process-window-size-smallest)
             (lambda (_process windows) windows)))
    (should (equal (my/process-window-size nil '(hidden pane)) '(pane)))
    (should (equal (my/process-window-size nil '(pane other)) '(pane)))
    ;; Not shown on the selected frame: every visible window counts.
    (should (equal (my/process-window-size nil '(hidden other more)) '(other more)))
    (should (equal (my/process-window-size nil '(hidden)) '(hidden)))))

;; gdb used to open its six windows over the whole IDE window, Claude's pane
;; included.
(ert-deftest st-ide-debug-stays-in-layout ()
  "SPC a i d: gdb's prompt in the output pane, the locals and the program
output split off that pane, the source in the editor; SPC a i r closes the
splits."
  (dolist (f '(my/ide-debug-start my/ide-display-in-editor my/ide-display-debug-io
               my/ide-debug-io-close my/ide-role-window
               my/ide-gdb-display-buffer my/ide-gdb-source-window
               my/ide-display-debug-pane my/ide-gdb-show-locals))
    (st-load 'defun f))
  (st-load 'defvar 'my/ide-gdb-locals-pending)
  ;; Hooked into gdb itself: window-purpose overrides `display-buffer-alist'.
  (should (cl-some (lambda (f) (equal f '(advice-add 'gdb-display-buffer :around
                                                     #'my/ide-gdb-display-buffer)))
                   (st-find 'advice-add)))
  (should (cl-some (lambda (f) (equal f '(advice-add 'gdb-display-source-buffer :around
                                                     #'my/ide-gdb-source-window)))
                   (st-find 'advice-add)))
  (st-only-window)
  (let* ((editor (selected-window))
         (pane (split-window editor -30 'right))
         (other (split-window editor 20 'right)) ; e.g. the AI pane
         (src (get-buffer-create "st-src.c"))
         (io (get-buffer-create "*input/output of st.out*"))
         (locals (get-buffer-create "*locals of st.out*"))
         (orig (lambda (_buf) 'gdb-default))
         gdb-args)
    (set-window-parameter editor 'my/role 'editor)
    (set-window-parameter pane 'my/role 'terminal)
    (set-window-parameter other 'my/role 'ide-ai)
    (cl-letf (((symbol-function 'gdb)
               (lambda (cmd) (setq gdb-args cmd)
                 (pop-to-buffer (get-buffer-create "*gud-st.out*"))))
              ((symbol-function 'evil-insert-state) #'ignore))
      (unwind-protect
          (progn
            (set-frame-parameter nil 'my/ide "/tmp/")
            (set-frame-parameter nil 'my/ide-zen t) ; output pane on the right
            (my/ide-debug-start "/tmp/st.out")
            (should (equal (split-string-and-unquote gdb-args) ; as gud splits it
                           '("gdb" "-i=mi"
                             "--eval-command=handle SIGHUP nostop noprint nopass"
                             "--eval-command=handle SIGCONT nostop noprint pass"
                             "/tmp/st.out")))
            (should-not gdb-many-windows)
            (should (equal (buffer-name (window-buffer pane)) "*gud-st.out*"))
            (should (eq (window-parameter other 'my/role) 'ide-ai)) ; untouched
            ;; Program output: a split of the output pane, reused after that;
            ;; gdb's other buffers (locals...) as gdb would show them.
            (let ((w (my/ide-gdb-display-buffer orig io)))
              (should (eq (window-parameter w 'my/role) 'debug-io))
              (should (eq (window-in-direction 'below pane) w)) ; zen: stacked
              (should (eq (my/ide-gdb-display-buffer orig io) w))
              (should (= 4 (length (window-list nil 'nomini)))))
            (should (eq (my/ide-gdb-display-buffer orig src) 'gdb-default))
            ;; The first stop opens the locals, under the gdb prompt; once.
            (should my/ide-gdb-locals-pending)
            (cl-letf (((symbol-function 'gdb-display-locals-buffer)
                       (lambda () (my/ide-gdb-display-buffer orig locals))))
              (my/ide-gdb-show-locals 'stopped)
              (let ((w (my/ide-role-window 'debug-locals)))
                (should (eq (window-buffer w) locals))
                (should (eq (window-in-direction 'below pane) w)))
              (should-not my/ide-gdb-locals-pending)
              (delete-window (my/ide-role-window 'debug-locals))
              (my/ide-gdb-show-locals 'stopped)
              (should-not (my/ide-role-window 'debug-locals)))
            (my/ide-gdb-display-buffer orig locals)
            ;; The source it stops in goes in the editor.
            (should (eq (my/ide-gdb-source-window orig src) editor))
            (should (eq (window-buffer editor) src))
            (my/ide-debug-io-close)
            (should-not (my/ide-role-window 'debug-io))
            (should-not (my/ide-role-window 'debug-locals))
            ;; Outside an IDE window, both actions pass.
            (set-frame-parameter nil 'my/ide nil)
            (should-not (my/ide-display-in-editor src nil))
            (should-not (my/ide-display-debug-io io nil)))
        (set-frame-parameter nil 'my/ide nil)
        (set-frame-parameter nil 'my/ide-zen nil)
        (dolist (b (list src io locals (get-buffer "*gud-st.out*")))
          (when (buffer-live-p b) (kill-buffer b)))
        (st-only-window)))))

;; ESC c (term.el's reset) lost all output after the first line wider than
;; the pane; earlier, `clear' alone kept old runs in the scrollback.
(ert-deftest st-ide-run-pane-keeps-long-output ()
  "The run pane drops its scrollback but keeps the screen, and a program's
lines wider than the pane all arrive."
  ;; With it on, output after a line wider than the pane vanished (Dec 25).
  (should-not (cl-some (lambda (f) (memq 'term-suppress-hard-newline f))
                       (st-find 'setq)))
  (require 'term)
  (st-load 'defun 'my/ide-term-drop-scrollback)
  (let ((buf (generate-new-buffer "st-term")))
    (unwind-protect
        (with-current-buffer buf
          (term-mode)
          (setq term-width 20 term-height 5)
          (term--reset-scroll-region)
          (setq-local term-home-marker (copy-marker (point-min)))
          (let ((proc (start-process "st-term" buf "true")))
            (set-process-filter proc #'ignore)
            (dolist (line '("old run 1" "old run 2" "old run 3" "old run 4"
                            "old run 5" "old run 6" "old run 7"))
              (term-emulate-terminal proc (concat line "\r\n")))
            (my/ide-term-drop-scrollback buf)
            (should-not (string-match-p "old run 1" (buffer-string)))
            (should (string-match-p "old run 7" (buffer-string)))
            (term-emulate-terminal proc "\e[H\e[J") ; what `clear' sends
            (term-emulate-terminal
             proc (concat "short\r\n" (make-string 50 ?x) "\r\nAFTER\r\n"))
            (should (string-match-p "AFTER" (buffer-string)))
            (should-not (string-match-p "old run" (buffer-string)))))
      (kill-buffer buf))))

(ert-deftest st-ide-zen-toggle ()
  "SPC a i z switches the layout both ways; SPC a i l keeps the one that's on;
outside the IDE it opens the IDE window first, in zen."
  (dolist (f '(my/ide-zen-toggle my/ide-reset-ide-layout my/ide-role-window))
    (st-load 'defun f))
  (let (built opened)
    (cl-letf (((symbol-function 'my/ide-zen-build) (lambda (&rest _) (push 'zen built)))
              ((symbol-function 'my/ide-build) (lambda (&rest _) (push 'ide built)))
              ((symbol-function 'my/ide-explorer-width) #'ignore)
              ((symbol-function 'my/claude-buffer-p) #'ignore)
              ((symbol-function 'my/merge-control-window) #'ignore)
              ((symbol-function 'my/ide-open)
               (lambda () (push t opened) (set-frame-parameter nil 'my/ide "/tmp/"))))
      (unwind-protect
          (progn
            (set-frame-parameter nil 'my/ide "/tmp/")
            (my/ide-zen-toggle)
            (should (frame-parameter nil 'my/ide-zen))
            (my/ide-reset-ide-layout)       ; SPC a i l stays in zen
            (my/ide-zen-toggle)
            (should-not (frame-parameter nil 'my/ide-zen))
            (should (equal built '(ide zen zen)))
            (should-not opened)
            ;; Not in an IDE window: open it, then zen.
            (set-frame-parameter nil 'my/ide nil)
            (setq built nil)
            (my/ide-zen-toggle)
            (should opened)
            (should (equal built '(zen)))
            ;; Not during a merge.
            (cl-letf (((symbol-function 'my/merge-control-window) #'selected-window))
              (should-error (my/ide-zen-toggle) :type 'user-error)))
        (set-frame-parameter nil 'my/ide nil)
        (set-frame-parameter nil 'my/ide-zen nil)
        (st-only-window)
        (set-window-parameter (selected-window) 'my/role nil)))))

(ert-deftest st-merge-colours-keep-the-code-readable ()
  "No light gray behind code: the bands only set a dark background, the
changed words are light on green, and each side's tag is dark on bright."
  (require 'ediff-init)
  (st-load 'defconst 'my/merge-tints)
  (st-load 'defun 'my/merge-faces)
  (my/merge-faces)
  ;; From the #RRGGBB itself: in batch, Emacs rounds colours to a terminal's.
  (cl-flet* ((rgb (c) (mapcar (lambda (i) (/ (string-to-number (substring c i (+ i 2)) 16) 255.0))
                              '(1 3 5)))
             (lum (c) (let ((rgb (mapcar (lambda (v) (if (<= v 0.04045) (/ v 12.92)
                                                       (expt (/ (+ v 0.055) 1.055) 2.4)))
                                         (rgb c))))
                        (+ (* 0.2126 (nth 0 rgb)) (* 0.7152 (nth 1 rgb)) (* 0.0722 (nth 2 rgb))))))
    (dolist (side '("A" "B" "C" "Ancestor"))
      (dolist (kind '("current" "even" "odd"))
        (let ((face (intern (format "ediff-%s-diff-%s" kind side))))
          (should (eq (face-attribute face :foreground) 'unspecified))
          (should (< (lum (face-attribute face :background)) 0.05))))  ; Ediff's gray: 0.4
      (let ((fine (intern (concat "ediff-fine-diff-" side))))
        ;; WCAG contrast: 4.5 is easy to read.
        (should (>= (/ (+ (lum (face-attribute fine :foreground)) 0.05)
                       (+ (lum (face-attribute fine :background)) 0.05))
                    4.5))))
    (let ((green (rgb (face-attribute 'ediff-fine-diff-B :background))))
      (should (> (nth 1 green) (* 1.5 (max (nth 0 green) (nth 2 green))))))))

(ert-deftest st-merge-control-panel-keys ()
  "c, C and e in the control panel; its help line says so."
  (st-load 'defun 'my/merge-keys)
  (st-load 'defun 'my/merge-brief-help)
  (let ((ediff-mode-map (make-sparse-keymap))
        (ediff-brief-message-string " Type ? for help"))
    (my/merge-keys)
    (should (eq (lookup-key ediff-mode-map "c") 'my/ide-ai-toggle))
    (should (eq (lookup-key ediff-mode-map "C") 'my/ide-ai-wider))
    (should (eq (lookup-key ediff-mode-map "e") 'my/merge-explorer-toggle))
    (should (eq (lookup-key ediff-mode-map "L") 'my/ide-reset-layout))
    (should (string-match-p "\\? help.*c Claude.*C wider.*e explorer.*L layout"
                            (my/merge-brief-help)))))

(ert-deftest st-merge-marker-colours ()
  "Git's conflict lines get their side's colour; other lines don't."
  (st-load 'defconst 'my/merge-marker-keywords)
  (with-temp-buffer
    (insert "<<<<<<< HEAD\na\n||||||| 83a0237\nb\n=======\nc\n>>>>>>> old-board\nx = y\n")
    (setq font-lock-defaults '(nil t))
    (font-lock-mode 1)
    (font-lock-add-keywords nil my/merge-marker-keywords 'append)
    (font-lock-ensure)
    (cl-flet ((face-at (re) (goto-char (point-min)) (re-search-forward re)
                (get-text-property (match-beginning 0) 'face)))
      (should (eq (face-at "^<<<") 'my/merge-marker-yours))
      (should (eq (face-at "^|||") 'my/merge-marker-base))
      (should (eq (face-at "^===") 'my/merge-marker-split))
      (should (eq (face-at "^>>>") 'my/merge-marker-theirs))
      (should-not (face-at "^x = y")))))

;;; Claude: scroll bar, classic mode

(ert-deftest st-claude-scroll-bar-and-classic-mode ()
  "Claude starts in classic mode (its chat in the buffer), its windows get a
scroll bar, scrolling is by pixels, and the buffer keeps a long chat."
  (dolist (f '(my/claude-classic-mode my/claude-scroll-bar my/claude-buffer-p))
    (st-load 'defun f))
  ;; Run from a Claude that Emacs started, the tests inherit the variable:
  ;; start without it.
  (let ((process-environment
         (cl-remove-if (lambda (e) (string-prefix-p "CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=" e))
                       process-environment)))
    (should (equal (process-lines-ignore-status "sh" "-c" "echo $CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN")
                   '("")))
    (should (equal (my/claude-classic-mode
                    (lambda () (getenv "CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN")))
                   "1"))
    (should-not (getenv "CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN"))) ; only for Claude
  (should (cl-find-if (lambda (f) (equal (cdr f) '('claude-code-ide--create-terminal-session
                                                  :around #'my/claude-classic-mode)))
                      (st-find 'advice-add)))
  (should (member '(pixel-scroll-precision-mode 1) (st-find 'pixel-scroll-precision-mode)))
  (let ((size (cl-find-if (lambda (f) (eq (nth 1 f) 'eat-term-scrollback-size)) (st-find 'setq))))
    (should (>= (eval (nth 2 size) t) (* 1024 1024))))
  (with-current-buffer (get-buffer-create "*claude-code[proj]*")
    (unwind-protect
        (progn (my/claude-scroll-bar)
               (should (eq vertical-scroll-bar 'right))
               (should (local-variable-p 'scroll-bar-width)))
      (kill-buffer)))
  (with-current-buffer (get-buffer-create "*ide-term[proj]*")  ; other terminals: no
    (unwind-protect
        (progn (my/claude-scroll-bar)
               (should-not (local-variable-p 'vertical-scroll-bar)))
      (kill-buffer))))

;;; ide-mode: a merge with the mouse

(defvar ediff-current-difference)
(defvar ediff-number-of-differences)

(ert-deftest st-merge-buttons-choose ()
  "Accept incoming copies B in, Deny copies A, Both puts A then B; a second
choice first puts the merge's own text back (no question), Undo only that."
  (st-load 'defvar-local 'my/merge-choices)
  (st-load 'defun 'my/merge-choose)
  (let (calls saved)
    (cl-letf (((symbol-function 'ediff-jump-to-difference) #'ignore)
              ((symbol-function 'ediff-recenter) #'ignore)
              ((symbol-function 'my/merge-buttons-refresh) #'ignore)
              ((symbol-function 'my/merge-saved-p) (lambda (_n) saved))
              ((symbol-function 'ediff-pop-diff)
               (lambda (n buf) (push (list 'pop n buf) calls) (setq saved nil)))
              ((symbol-function 'ediff-copy-diff)
               (lambda (n from to &optional _batch text)
                 (push (list 'copy n from to text) calls) (setq saved t)))
              ((symbol-function 'ediff-get-region-contents)
               (lambda (_n buf _ctl) (if (eq buf 'A) "yours\n" "theirs\n"))))
      (with-temp-buffer
        (my/merge-choose 0 'incoming)
        (should (equal (pop calls) '(copy 0 B C nil)))
        (should (eq (alist-get 0 my/merge-choices) 'incoming))
        (my/merge-choose 0 'yours)                 ; changed my mind
        (should (equal (reverse calls) '((pop 0 C) (copy 0 A C nil))))
        (setq calls nil)
        (my/merge-choose 0 'both)
        (should (equal (reverse calls) '((pop 0 C) (copy 0 nil C "yours\ntheirs\n"))))
        (setq calls nil)
        (my/merge-choose 0 'undo)
        (should (equal calls '((pop 0 C))))
        (should-not my/merge-choices)))))

(ert-deftest st-merge-bar-buttons ()
  "The bar: which difference and where it stands, then buttons that a click
runs; Undo only once something was chosen."
  (st-load 'defvar-local 'my/merge-choices)
  (st-load 'defface 'my/merge-bar)
  (dolist (f '(my/merge-bar my/merge-button my/merge-status))
    (st-load 'defun f))
  (let ((ediff-current-difference 0)
        (ediff-number-of-differences 2)
        clicked)
    (cl-letf (((symbol-function 'ediff-get-state-of-merge) (lambda (_n) "combined"))
              ((symbol-function 'my/merge-click) (lambda (_ctl fn) (setq clicked fn))))
      (with-temp-buffer
        (let ((bar (my/merge-bar (current-buffer) 0)))
          (should (string-match-p "▶ 1/2 · conflict" bar))
          (should (string-match-p "✔ Accept incoming.*✘ Deny.*⧉ Both" bar))
          (should-not (string-match-p "Undo" bar))
          (let ((cmd (lookup-key (get-text-property (string-match "Accept" bar) 'keymap bar)
                                 [mouse-1])))
            (funcall cmd nil)
            (should (functionp clicked))))
        (setq my/merge-choices '((1 . incoming)))
        (let ((bar (my/merge-bar (current-buffer) 1)))
          (should (string-match-p "you accepted incoming" bar))
          (should (string-match-p "↶ Undo" bar)))))))

;;; Speed: drags, Claude's output, garbage collection

(ert-deftest st-drag-keeps-going-over-fringes ()
  "A drag of an edge isn't ended by a movement over a fringe or scroll bar."
  (st-load 'defun 'my/drag-line-keep-going)
  (let (installed)
    (cl-letf (((symbol-function 'set-transient-map)
               (lambda (map &rest _) (setq installed map))))
      (my/drag-line-keep-going (lambda () (set-transient-map (make-sparse-keymap)))))
    (dolist (area '(left-fringe right-fringe vertical-scroll-bar))
      (should (eq (lookup-key installed (vector area)) installed))))
  (should (cl-find-if (lambda (f) (equal (cdr f) '('mouse-drag-line :around #'my/drag-line-keep-going)))
                      (st-find 'advice-add))))

(ert-deftest st-terminals-resize-after-the-drop ()
  "While an edge is dragged the terminals keep their size; once it's let
go they get the new one, once."
  (st-load 'defvar 'my/process-resize-pending)
  (dolist (f '(my/process-resize-after-drag my/process-resize-after-drop))
    (st-load 'defun f))
  (let ((resized 0))
    (cl-flet ((adjust () (cl-incf resized)))
      (let ((track-mouse 'dragging))
        (my/process-resize-after-drag #'adjust)
        (my/process-resize-after-drag #'adjust))
      (should (= resized 0))
      (should my/process-resize-pending)
      (cl-letf (((symbol-function 'window--adjust-process-windows)
                 (lambda () (my/process-resize-after-drag #'adjust))))
        (my/process-resize-after-drop)
        (should (= resized 1))
        (should-not my/process-resize-pending)
        (my/process-resize-after-drop)            ; nothing held back: nothing
        (should (= resized 1))))))

(ert-deftest st-claude-plain-mode-line ()
  "Claude's terminals get a plain mode line with their name; others don't."
  (dolist (f '(my/claude-mode-line my/claude-buffer-p))
    (st-load 'defun f))
  (with-current-buffer (get-buffer-create "*claude-code[ide-demo:3]*")
    (unwind-protect
        (progn (my/claude-mode-line)
               ;; (format-mode-line gives "" in batch: run its parts instead.)
               (should (member " Claude · " mode-line-format))
               (should (equal (eval (cadr (assq :eval mode-line-format)) t) "ide-demo:3")))
      (kill-buffer)))
  (with-current-buffer (get-buffer-create "*ide-term[x]*")
    (unwind-protect
        (progn (my/claude-mode-line)
               (should-not (local-variable-p 'mode-line-format)))
      (kill-buffer))))

(ert-deftest st-gc-when-idle ()
  "Garbage is collected when idle, once a quarter of the threshold piled up."
  (st-load 'defun 'my/gc-when-idle)
  (let (factor)
    (cl-letf (((symbol-function 'garbage-collect-maybe) (lambda (f) (setq factor f))))
      (my/gc-when-idle))
    (should (eql factor 4)))
  (should (cl-find-if (lambda (f) (equal (nth 2 f) '(run-with-idle-timer 10 t #'my/gc-when-idle)))
                      (st-find 'setq))))

(ert-deftest st-restart-skips-closed-frames ()
  "SPC q r doesn't stop on an emacsclient whose first frame was closed."
  (st-load 'defun 'my/restart-skip-closed-frame)
  (let ((client (make-pipe-process :name "st-client" :noquery t))
        (dead (make-symbol "dead"))
        called)
    (unwind-protect
        (cl-letf (((symbol-function 'frame-live-p) (lambda (f) (not (eq f dead)))))
          (let ((fn (lambda (&rest _) (setq called t) '(restart-emacs-file . "x"))))
            (process-put client 'frame dead)
            (should-not (my/restart-skip-closed-frame fn (cons 'client client)))
            (should-not called)
            (process-put client 'frame (selected-frame))
            (should (my/restart-skip-closed-frame fn (cons 'client client)))
            (should called)))
      (delete-process client)))
  (should (cl-find-if (lambda (f) (equal (cdr f) '('restart-emacs--record-tty-file :around
                                                   #'my/restart-skip-closed-frame)))
                      (st-find 'advice-add))))

(ert-deftest st-qutebrowser-edit ()
  "Text opened from qutebrowser gets the send-it-back line; other files don't."
  (st-load 'defun 'my/qutebrowser-edit-setup)
  (with-temp-buffer
    (setq buffer-file-name "/tmp/qutebrowser-editor-abc123")
    (my/qutebrowser-edit-setup)
    (should (string-match-p ":wq" header-line-format)))
  (with-temp-buffer
    (setq buffer-file-name "/tmp/notes.txt")
    (my/qutebrowser-edit-setup)
    (should-not (local-variable-p 'header-line-format)))
  (should (cl-find-if (lambda (f) (equal (cdr f) '('text-mode-hook #'my/qutebrowser-edit-setup)))
                      (st-find 'add-hook))))

(ert-deftest st-qutebrowser-key ()
  "SPC a q starts qutebrowser on the address under the cursor, or bare."
  (st-load 'defun 'my/qutebrowser)
  (let (calls)
    (cl-letf (((symbol-function 'executable-find) (lambda (_) "/usr/bin/qutebrowser"))
              ((symbol-function 'call-process) (lambda (&rest args) (push args calls) 0)))
      (with-temp-buffer
        (insert "see https://example.com/page here")
        (goto-char 10)
        (my/qutebrowser)
        (erase-buffer)
        (insert "no link")
        (my/qutebrowser)))
    ;; Started detached (BUFFER 0), with the URL, then without one.
    (should (equal (reverse calls)
                   '(("qutebrowser" nil 0 nil "https://example.com/page")
                     ("qutebrowser" nil 0 nil)))))
  (should (cl-find-if (lambda (f) (equal (cdr f) '("aQ" #'my/qutebrowser)))
                      (st-find 'spacemacs/set-leader-keys))))

(ert-deftest st-browser-in-emacs ()
  "SPC a q opens EAF's browser in this window: the address under the
cursor, else it asks; without EAF or its Qt parts it says what's missing."
  (st-load 'defvar 'my/eaf-python-ok)
  (st-load 'defun 'my/eaf-python-ok-p)
  (st-load 'defun 'my/browser)
  (let ((real-require (symbol-function 'require))
        opened asked msg loaded (installed t) (python t))
    (cl-letf (((symbol-function 'locate-library) (lambda (_) (and installed "/x/eaf-browser.el")))
              ((symbol-function 'require)
               (lambda (feature &rest rest)
                 (if (memq feature '(eaf eaf-browser))
                     (push feature loaded)
                   (apply real-require feature rest))))
              ((symbol-function 'my/eaf-python-ok-p) (lambda () python))
              ((symbol-function 'eaf-open-browser) (lambda (url) (setq opened url)))
              ((symbol-function 'eaf-open-browser-with-history) (lambda () (interactive) (setq asked t)))
              ((symbol-function 'message) (lambda (fmt &rest args) (setq msg (apply #'format fmt args)))))
      (with-temp-buffer
        (insert "see https://example.com/page here")
        (goto-char 10)
        (my/browser)
        (should (equal opened "https://example.com/page"))
        ;; eaf-browser.el needs eaf.el's functions but doesn't load it.
        (should (equal (reverse loaded) '(eaf eaf-browser)))
        (erase-buffer)
        (insert "no link")
        (my/browser)
        (should asked)
        (setq python nil)
        (my/browser)
        (should (string-match-p "sudo apt install python3-pyqt6.qtwebengine" msg))
        (setq installed nil)
        (my/browser)
        (should (string-match-p "setup.py" msg)))))
  (should (cl-find-if (lambda (f) (equal (cdr f) '("aq" #'my/browser)))
                      (st-find 'spacemacs/set-leader-keys)))
  ;; The page gets its keys: EAF buffers start in Emacs state.
  (should (cl-find-if (lambda (f) (equal f '(evil-set-initial-state 'eaf-mode 'emacs)))
                      (st-find 'with-eval-after-load)
                      :key (lambda (f) (nth 2 f)))))

;;; test_spacemacs.el ends here
