;; -*- mode: emacs-lisp; lexical-binding: t -*-
;; This file is loaded by Spacemacs at startup.
;; It must be stored in your home directory.

(defun dotspacemacs/layers ()
  "Layer configuration:
This function should only modify configuration layer settings."
  (setq-default
   ;; Base distribution to use. This is a layer contained in the directory
   ;; `+distribution'. For now available distributions are `spacemacs-base'
   ;; or `spacemacs'. (default 'spacemacs)
   dotspacemacs-distribution 'spacemacs

   ;; Lazy installation of layers (i.e. layers are installed only when a file
   ;; with a supported type is opened). Possible values are `all', `unused'
   ;; and `nil'. `unused' will lazy install only unused layers (i.e. layers
   ;; not listed in variable `dotspacemacs-configuration-layers'), `all' will
   ;; lazy install any layer that support lazy installation even the layers
   ;; listed in `dotspacemacs-configuration-layers'. `nil' disable the lazy
   ;; installation feature and you have to explicitly list a layer in the
   ;; variable `dotspacemacs-configuration-layers' to install it.
   ;; (default 'unused)
   dotspacemacs-enable-lazy-installation 'unused

   ;; If non-nil then Spacemacs will ask for confirmation before installing
   ;; a layer lazily. (default t)
   dotspacemacs-ask-for-lazy-installation t

   ;; List of additional paths where to look for configuration layers.
   ;; Paths must have a trailing slash (i.e. "~/.mycontribs/")
   dotspacemacs-configuration-layer-path '()

   ;; List of configuration layers to load.
   dotspacemacs-configuration-layers
   '(
     ;; ----------------------------------------------------------------
     ;; Example of useful layers you may want to use right away.
     ;; Uncomment some layer names and press `SPC f e R' (Vim style) or
     ;; `M-m f e R' (Emacs style) to install them.
     ;; ----------------------------------------------------------------
     ;; --- carried over from the 2019 home_backup .spacemacs ---
     ;; Backends pinned to what these layers used before the lsp layer was
     ;; added below (enabling lsp would otherwise switch them to LSP servers
     ;; that aren't installed).
     (javascript :variables javascript-backend 'tern)
     html
     (python :variables python-backend 'anaconda)
     themes-megapack
     auto-completion
     ;; better-defaults
     emacs-lisp
     git
     helm
     ;; --- added: markdown with a side-by-side live preview (see user-config) ---
     (markdown :variables markdown-live-preview-engine 'eww)
     ;; --- added: Org for the backlog (issues/TODO.org): TODO/DONE, checkboxes,
     ;; folding, agenda (SPC a o a), capture (SPC a o c); github support adds
     ;; an export to GitHub-flavoured markdown (ox-gfm) ---
     (org :variables org-enable-github-support t)
     ;; --- added: LaTeX with live PDF preview (TeX Live 2026 + texlab; see user-config) ---
     lsp
     (latex :variables
            latex-backend 'lsp                ; texlab: completion, diagnostics, outline
            latex-build-command "LatexMk"
            latex-refresh-preview t           ; reload the PDF after each build
            latex-view-pdf-in-split-window t  ; PDF opens beside the source
            latex-enable-folding t)           ; SPC m z: fold \cite, \ref, environments
     pdf                                      ; pdf-tools viewer (SyncTeX jumps both ways)
     multiple-cursors
     ;; org
     (shell :variables
            shell-default-height 50
            shell-default-position 'bottom)
     ;; spell-checking
     ;; syntax-checking
     ;; version-control
     (llm-client :variables llm-client-enable-gptel t) ; gptel chat (SPC $ g ...)
     ;; --- added: C for ide-mode (SPC a i b / r / d): completion, errors as
     ;; you type and go-to-definition from clangd (sudo apt install clangd).
     ;; TI C2000 projects build with CCS instead (ide/ccs.sh) ---
     (c-c++ :variables c-c++-backend 'lsp-clangd)
     treemacs)


   ;; List of additional packages that will be installed without being wrapped
   ;; in a layer (generally the packages are installed only and should still be
   ;; loaded using load/require/use-package in the user-config section below in
   ;; this file). If you need some configuration for these packages, then
   ;; consider creating a layer. You can also put the configuration in
   ;; `dotspacemacs/user-config'. To use a local version of a package, use the
   ;; `:location' property: '(your-package :location "~/path/to/your-package/")
   ;; Also include the dependencies as they will not be resolved automatically.
   dotspacemacs-additional-packages '(auctex-cont-latexmk ; continuous latexmk, errors inline
                                      preview-auto        ; inline math previews as you type
                                      eat                 ; pure-elisp terminal for Claude Code
                                      (claude-code-ide :location
                                                       (recipe :fetcher github
                                                               :repo "manzaltu/claude-code-ide.el")))

   ;; A list of packages that cannot be updated.
   dotspacemacs-frozen-packages '()

   ;; A list of packages that will not be installed and loaded.
   dotspacemacs-excluded-packages '()

   ;; Defines the behaviour of Spacemacs when installing packages.
   ;; Possible values are `used-only', `used-but-keep-unused' and `all'.
   ;; `used-only' installs only explicitly used packages and deletes any unused
   ;; packages as well as their unused dependencies. `used-but-keep-unused'
   ;; installs only the used packages but won't delete unused ones. `all'
   ;; installs *all* packages supported by Spacemacs and never uninstalls them.
   ;; (default is `used-only')
   dotspacemacs-install-packages 'used-only))

(defun dotspacemacs/init ()
  "Initialization:
This function is called at the very beginning of Spacemacs startup,
before layer configuration.
It should only modify the values of Spacemacs settings."
  ;; This setq-default sexp is an exhaustive list of all the supported
  ;; spacemacs settings.
  (setq-default
   ;; Maximum allowed time in seconds to contact an ELPA repository.
   ;; (default 5)
   dotspacemacs-elpa-timeout 5

   ;; Set `gc-cons-threshold' and `gc-cons-percentage' when startup finishes.
   ;; This is an advanced option and should not be changed unless you suspect
   ;; performance issues due to garbage collection operations.
   ;; (default '(100000000 0.1))
   dotspacemacs-gc-cons '(100000000 0.1)

   ;; Set `read-process-output-max' when startup finishes.
   ;; This defines how much data is read from a foreign process.
   ;; Setting this >= 1 MB should increase performance for lsp servers
   ;; in emacs 27.
   ;; (default (* 1024 1024))
   dotspacemacs-read-process-output-max (* 1024 1024)

   ;; If non-nil then Spacelpa repository is the primary source to install
   ;; a locked version of packages. If nil then Spacemacs will install the
   ;; latest version of packages from MELPA. Spacelpa is currently in
   ;; experimental state please use only for testing purposes.
   ;; (default nil)
   dotspacemacs-use-spacelpa nil

   ;; If non-nil then verify the signature for downloaded Spacelpa archives.
   ;; (default t)
   dotspacemacs-verify-spacelpa-archives t

   ;; If non-nil then spacemacs will check for updates at startup
   ;; when the current branch is not `develop'. Note that checking for
   ;; new versions works via git commands, thus it calls GitHub services
   ;; whenever you start Emacs. (default nil)
   dotspacemacs-check-for-update nil

   ;; If non-nil, a form that evaluates to a package directory. For example, to
   ;; use different package directories for different Emacs versions, set this
   ;; to `emacs-version'. (default 'emacs-version)
   dotspacemacs-elpa-subdirectory 'emacs-version

   ;; One of `vim', `emacs' or `hybrid'.
   ;; `hybrid' is like `vim' except that `insert state' is replaced by the
   ;; `hybrid state' with `emacs' key bindings. The value can also be a list
   ;; with `:variables' keyword (similar to layers). Check the editing styles
   ;; section of the documentation for details on available variables.
   ;; (default 'vim)
   dotspacemacs-editing-style 'vim

   ;; If non-nil show the version string in the Spacemacs buffer. It will
   ;; appear as (spacemacs version)@(emacs version)
   ;; (default t)
   dotspacemacs-startup-buffer-show-version t

   ;; Specify the startup banner. Default value is `official', it displays
   ;; the official spacemacs logo. An integer value is the index of text
   ;; banner, `random' chooses a random text banner in `core/banners'
   ;; directory. A string value must be a path to an image format supported
   ;; by your Emacs build.
   ;; If the value is nil then no banner is displayed. (default 'official)
   ;; dotspacemacs-startup-banner "~/.emacs.d/private/banners/spaceship.png"
   dotspacemacs-startup-banner
   (let ((imgs (directory-files "~/.emacs.d/core/banners/img" t "\\.png\\'")))
     (nth (random (length imgs)) imgs))

   ;; Scale factor controls the scaling (size) of the startup banner. Default
   ;; value is `auto' for scaling the logo automatically to fit all buffer
   ;; contents, to a maximum of the full image height and a minimum of 3 line
   ;; heights. If set to a number (int or float) it is used as a constant
   ;; scaling factor for the default logo size.
   dotspacemacs-startup-banner-scale 'auto

   ;; List of items to show in startup buffer or an association list of
   ;; the form `(list-type . list-size)`. If nil then it is disabled.
   ;; Possible values for list-type are:
   ;; `recents' `recents-by-project' `bookmarks' `projects' `agenda' `todos'.
   ;; List sizes may be nil, in which case
   ;; `spacemacs-buffer-startup-lists-length' takes effect.
   ;; The exceptional case is `recents-by-project', where list-type must be a
   ;; pair of numbers, e.g. `(recents-by-project . (7 .  5))', where the first
   ;; number is the project limit and the second the limit on the recent files
   ;; within a project.
   dotspacemacs-startup-lists '((recents . 5)
                                (projects . 7))

   ;; True if the home buffer should respond to resize events. (default t)
   dotspacemacs-startup-buffer-responsive t

   ;; Show numbers before the startup list lines. (default t)
   dotspacemacs-show-startup-list-numbers t

   ;; The maximum delay in seconds between number key presses. (default 0.4)
   dotspacemacs-startup-buffer-multi-digit-delay 0.4

   ;; If non-nil, show file icons for entries and headings on Spacemacs home buffer.
   ;; This has no effect in terminal or if "nerd-icons" package or the font
   ;; is not installed. (default nil)
   dotspacemacs-startup-buffer-show-icons nil

   ;; Default major mode for a new empty buffer. Possible values are mode
   ;; names such as `text-mode'; and `nil' to use Fundamental mode.
   ;; (default `text-mode')
   dotspacemacs-new-empty-buffer-major-mode 'text-mode

   ;; Default major mode of the scratch buffer (default `text-mode')
   dotspacemacs-scratch-mode 'text-mode

   ;; If non-nil, *scratch* buffer will be persistent. Things you write down in
   ;; *scratch* buffer will be saved and restored automatically.
   dotspacemacs-scratch-buffer-persistent nil

   ;; If non-nil, `kill-buffer' on *scratch* buffer
   ;; will bury it instead of killing.
   dotspacemacs-scratch-buffer-unkillable nil

   ;; Initial message in the scratch buffer, such as "Welcome to Spacemacs!"
   ;; (default nil)
   dotspacemacs-initial-scratch-message nil

   ;; List of themes, the first of the list is loaded when spacemacs starts.
   ;; Press `SPC T n' to cycle to the next theme in the list (works great
   ;; with 2 themes variants, one dark and one light). A theme from external
   ;; package can be defined with `:package', or a theme can be defined with
   ;; `:location' to download the theme package, refer the themes section in
   ;; DOCUMENTATION.org for the full theme specifications.
   dotspacemacs-themes '(ujelly
                         solarized-light)

   ;; Set the theme for the Spaceline. Supported themes are `spacemacs',
   ;; `all-the-icons', `custom', `doom', `vim-powerline' and `vanilla'. The
   ;; first three are spaceline themes. `doom' is the doom-emacs mode-line.
   ;; `vanilla' is default Emacs mode-line. `custom' is a user defined themes,
   ;; refer to the DOCUMENTATION.org for more info on how to create your own
   ;; spaceline theme. Value can be a symbol or list with additional properties.
   ;; (default '(spacemacs :separator wave :separator-scale 1.5))
   dotspacemacs-mode-line-theme '(spacemacs :separator wave :separator-scale 1.5)

   ;; If non-nil the cursor color matches the state color in GUI Emacs.
   ;; (default t)
   dotspacemacs-colorize-cursor-according-to-state t

   ;; Default font or prioritized list of fonts. This setting has no effect when
   ;; running Emacs in terminal. The font set here will be used for `default' and
   ;; `fixed-pitch' faces. The `:size' can be specified as
   ;; a non-negative integer (pixel size), or a floating-point (point size).
   ;; Point size is recommended, because it's device independent. (default 10.0)
   ;; First font found wins. Space Mono lives in ~/.local/share/fonts/SpaceMono.
   dotspacemacs-default-font '(("Space Mono"
                                :size 17
                                :weight normal
                                :width normal)
                               ("DejaVu Sans Mono"
                                :size 17
                                :weight normal
                                :width normal))

   ;; Default icons font, it can be `all-the-icons' or `nerd-icons'.
   dotspacemacs-default-icons-font 'all-the-icons

   ;; The leader key (default "SPC")
   dotspacemacs-leader-key "SPC"

   ;; The key used for Emacs commands `M-x' (after pressing on the leader key).
   ;; (default "SPC")
   dotspacemacs-emacs-command-key "SPC"

   ;; The key used for Vim Ex commands (default ":")
   dotspacemacs-ex-command-key ":"

   ;; The leader key accessible in `emacs state' and `insert state'
   ;; (default "M-m")
   dotspacemacs-emacs-leader-key "M-m"

   ;; Major mode leader key is a shortcut key which is the equivalent of
   ;; pressing `<leader> m`. Set it to `nil` to disable it. (default ",")
   dotspacemacs-major-mode-leader-key ","

   ;; Major mode leader key accessible in `emacs state' and `insert state'.
   ;; (default "C-M-m" for terminal mode, "M-<return>" for GUI mode).
   ;; Thus M-RET should work as leader key in both GUI and terminal modes.
   ;; C-M-m also should work in terminal mode, but not in GUI mode.
   dotspacemacs-major-mode-emacs-leader-key (if window-system "M-<return>" "C-M-m")

   ;; These variables control whether separate commands are bound in the GUI to
   ;; the key pairs `C-i', `TAB' and `C-m', `RET'.
   ;; Setting it to a non-nil value, allows for separate commands under `C-i'
   ;; and TAB or `C-m' and `RET'.
   ;; In the terminal, these pairs are generally indistinguishable, so this only
   ;; works in the GUI. (default nil)
   dotspacemacs-distinguish-gui-tab nil

   ;; Name of the default layout (default "Default")
   dotspacemacs-default-layout-name "Default"

   ;; If non-nil the default layout name is displayed in the mode-line.
   ;; (default nil)
   dotspacemacs-display-default-layout nil

   ;; If non-nil then the last auto saved layouts are resumed automatically upon
   ;; start. (default nil)
   dotspacemacs-auto-resume-layouts nil

   ;; If non-nil, auto-generate layout name when creating new layouts. Only has
   ;; effect when using the "jump to layout by number" commands. (default nil)
   dotspacemacs-auto-generate-layout-names nil

   ;; Size (in MB) above which spacemacs will prompt to open the large file
   ;; literally to avoid performance issues. Opening a file literally means that
   ;; no major mode or minor modes are active. (default is 1)
   dotspacemacs-large-file-size 1

   ;; Location where to auto-save files. Possible values are `original' to
   ;; auto-save the file in-place, `cache' to auto-save the file to another
   ;; file stored in the cache directory and `nil' to disable auto-saving.
   ;; (default 'cache)
   dotspacemacs-auto-save-file-location 'cache

   ;; Maximum number of rollback slots to keep in the cache. (default 5)
   dotspacemacs-max-rollback-slots 5

   ;; If non-nil, the paste transient-state is enabled. While enabled, after you
   ;; paste something, pressing `C-j' and `C-k' several times cycles through the
   ;; elements in the `kill-ring'. (default nil)
   dotspacemacs-enable-paste-transient-state nil

   ;; Which-key delay in seconds. The which-key buffer is the popup listing
   ;; the commands bound to the current keystroke sequence. (default 0.4)
   dotspacemacs-which-key-delay 0.4

   ;; Which-key frame position. Possible values are `right', `bottom' and
   ;; `right-then-bottom'. right-then-bottom tries to display the frame to the
   ;; right; if there is insufficient space it displays it at the bottom.
   ;; It is also possible to use a posframe with the following cons cell
   ;; `(posframe . position)' where position can be one of `center',
   ;; `top-center', `bottom-center', `top-left-corner', `top-right-corner',
   ;; `top-right-corner', `bottom-left-corner' or `bottom-right-corner'
   ;; (default 'bottom)
   dotspacemacs-which-key-position 'bottom

   ;; Control where `switch-to-buffer' displays the buffer. If nil,
   ;; `switch-to-buffer' displays the buffer in the current window even if
   ;; another same-purpose window is available. If non-nil, `switch-to-buffer'
   ;; displays the buffer in a same-purpose window even if the buffer can be
   ;; displayed in the current window. (default nil)
   dotspacemacs-switch-to-buffer-prefers-purpose nil

   ;; Make consecutive tab key presses after commands such as
   ;; `spacemacs/alternate-buffer' (SPC TAB) cycle through previous
   ;; buffers/windows/etc. Please see the option's docstring for more information.
   ;; Set the option to t in order to enable cycling for all current and
   ;; future cycling commands. Alternatively, choose a subset of the currently
   ;; supported commands: '(alternate-buffer alternate-window). (default nil)
   dotspacemacs-enable-cycling nil

   ;; Whether side windows (such as those created by treemacs or neotree)
   ;; are kept or minimized by `spacemacs/toggle-maximize-window' (SPC w m).
   ;; (default t)
   dotspacemacs-maximize-window-keep-side-windows t

   ;; If nil, no load-hints enabled. If t, enable the `load-hints' which will
   ;; put the most likely path on the top of `load-path' to reduce walking
   ;; through the whole `load-path'. It's an experimental feature to speedup
   ;; Spacemacs on Windows. Refer the FAQ.org "load-hints" session for details.
   dotspacemacs-enable-load-hints nil

   ;; If non-nil, enable the `package-quickstart' feature to avoid activating
   ;; all package autoloads one by one.
   ;; Requires building and maintaining a quickstart autoload file for all
   ;; installed packages.
   ;; Refer to the FAQ.org "package-quickstart" section for details.
   ;; (default nil)
   dotspacemacs-enable-package-quickstart nil

   ;; If non-nil a progress bar is displayed when spacemacs is loading. This
   ;; may increase the boot time on some systems and emacs builds, set it to
   ;; nil to boost the loading time. (default t)
   dotspacemacs-loading-progress-bar t

   ;; If non-nil the frame is fullscreen when Emacs starts up. (default nil)
   ;; (Emacs 24.4+ only)
   dotspacemacs-fullscreen-at-startup nil

   ;; If non-nil `spacemacs/toggle-fullscreen' will not use native fullscreen.
   ;; Use to disable fullscreen animations in OSX. (default nil)
   dotspacemacs-fullscreen-use-non-native nil

   ;; If non-nil the frame is maximized when Emacs starts up.
   ;; Takes effect only if `dotspacemacs-fullscreen-at-startup' is nil.
   ;; (default t) (Emacs 24.4+ only)
   dotspacemacs-maximized-at-startup nil

   ;; If non-nil the frame is undecorated when Emacs starts up. Combine this
   ;; variable with `dotspacemacs-maximized-at-startup' to obtain fullscreen
   ;; without external boxes. Also disables the internal border. (default nil)
   dotspacemacs-undecorated-at-startup nil

   ;; A value from the range (0..100), in increasing opacity, which describes
   ;; the transparency level of a frame when it's active or selected.
   ;; Transparency can be toggled through `toggle-transparency'. (default 90)
   dotspacemacs-active-transparency 90

   ;; A value from the range (0..100), in increasing opacity, which describes
   ;; the transparency level of a frame when it's inactive or deselected.
   ;; Transparency can be toggled through `toggle-transparency'. (default 90)
   dotspacemacs-inactive-transparency 90

   ;; A value from the range (0..100), in increasing opacity, which describes the
   ;; transparency level of a frame background when it's active or selected. Transparency
   ;; can be toggled through `toggle-background-transparency'. (default 90)
   dotspacemacs-background-transparency 90

   ;; If non-nil show the titles of transient states. (default t)
   dotspacemacs-show-transient-state-title t

   ;; If non-nil show the color guide hint for transient state keys. (default t)
   dotspacemacs-show-transient-state-color-guide t

   ;; If non-nil unicode symbols are displayed in the mode line.
   ;; If you use Emacs as a daemon and wants unicode characters only in GUI set
   ;; the value to quoted `display-graphic-p'. (default t)
   dotspacemacs-mode-line-unicode-symbols t

   ;; If non-nil smooth scrolling (native-scrolling) is enabled. Smooth
   ;; scrolling overrides the default behavior of Emacs which recenters point
   ;; when it reaches the top or bottom of the screen. (default t)
   dotspacemacs-smooth-scrolling t

   ;; Show the scroll bar while scrolling. The auto hide time can be configured
   ;; by setting this variable to a number. (default t)
   dotspacemacs-scroll-bar-while-scrolling t

   ;; Control line numbers activation.
   ;; If set to `t', `relative' or `visual' then line numbers are enabled in all
   ;; `prog-mode' and `text-mode' derivatives. If set to `relative', line
   ;; numbers are relative. If set to `visual', line numbers are also relative,
   ;; but only visual lines are counted. For example, folded lines will not be
   ;; counted and wrapped lines are counted as multiple lines.
   ;; This variable can also be set to a property list for finer control:
   ;; '(:relative nil
   ;;   :visual nil
   ;;   :disabled-for-modes dired-mode
   ;;                       doc-view-mode
   ;;                       markdown-mode
   ;;                       org-mode
   ;;                       pdf-view-mode
   ;;                       text-mode
   ;;   :size-limit-kb 1000)
   ;; When used in a plist, `visual' takes precedence over `relative'.
   ;; (default nil)
   dotspacemacs-line-numbers t

   ;; Code folding method. Possible values are `evil', `origami' and `vimish'.
   ;; (default 'evil)
   dotspacemacs-folding-method 'evil

   ;; If non-nil and `dotspacemacs-activate-smartparens-mode' is also non-nil,
   ;; `smartparens-strict-mode' will be enabled in programming modes.
   ;; (default nil)
   dotspacemacs-smartparens-strict-mode nil

   ;; If non-nil smartparens-mode will be enabled in programming modes.
   ;; (default t)
   dotspacemacs-activate-smartparens-mode t

   ;; If non-nil pressing the closing parenthesis `)' key in insert mode passes
   ;; over any automatically added closing parenthesis, bracket, quote, etc...
   ;; This can be temporary disabled by pressing `C-q' before `)'.
   ;; Only effective when `dotspacemacs-activate-smartparens-mode' is non-nil.
   ;; Redundant when `smartparens-strict-mode' is enabled. (default nil)
   dotspacemacs-smart-closing-parenthesis nil

   ;; Select a scope to highlight delimiters. Possible values are `any',
   ;; `current', `all' or `nil'. Default is `all' (highlight any scope and
   ;; emphasis the current one). (default 'all)
   dotspacemacs-highlight-delimiters 'all

   ;; If non-nil, start an Emacs server if one is not already running.
   ;; (default nil)
   dotspacemacs-enable-server nil

   ;; Set the emacs server socket location.
   ;; If nil, uses whatever the Emacs default is, otherwise a directory path
   ;; like \"~/.emacs.d/server\". It has no effect if
   ;; `dotspacemacs-enable-server' is nil.
   ;; (default nil)
   dotspacemacs-server-socket-dir nil

   ;; If non-nil, advise quit functions to keep server open when quitting.
   ;; (default nil)
   dotspacemacs-persistent-server nil

   ;; List of search tool executable names. Spacemacs uses the first installed
   ;; tool of the list. Supported tools are `rg', `ag', `ack' and `grep'.
   ;; (default '("rg" "ag" "ack" "grep"))
   dotspacemacs-search-tools '("rg" "ag" "ack" "grep")

   ;; The backend used for undo/redo functionality. Possible values are
   ;; `undo-redo', `undo-fu' and `undo-tree' see also `evil-undo-system'.
   ;; Note that saved undo history does not get transferred when changing
   ;; your undo system from or to undo-tree. (default `undo-redo')
   dotspacemacs-undo-system 'undo-redo

   ;; Format specification for setting the frame title.
   ;; %a - the `abbreviated-file-name', or `buffer-name'
   ;; %t - `projectile-project-name'
   ;; %I - `invocation-name'
   ;; %S - `system-name'
   ;; %U - contents of $USER
   ;; %b - buffer name
   ;; %f - visited file name
   ;; %F - frame name
   ;; %s - process status
   ;; %p - percent of buffer above top of window, or Top, Bot or All
   ;; %P - percent of buffer above bottom of window, perhaps plus Top, or Bot or All
   ;; %m - mode name
   ;; %n - Narrow if appropriate
   ;; %z - mnemonics of buffer, terminal, and keyboard coding systems
   ;; %Z - like %z, but including the end-of-line format
   ;; If nil then Spacemacs uses default `frame-title-format' to avoid
   ;; performance issues, instead of calculating the frame title by
   ;; `spacemacs/title-prepare' all the time.
   ;; (default "%I@%S")
   dotspacemacs-frame-title-format "%I@%S"

   ;; Format specification for setting the icon title format
   ;; (default nil - same as frame-title-format)
   dotspacemacs-icon-title-format nil

   ;; Color highlight trailing whitespace in all prog-mode and text-mode derived
   ;; modes such as c++-mode, python-mode, emacs-lisp, html-mode, rst-mode etc.
   ;; (default t)
   dotspacemacs-show-trailing-whitespace t

   ;; Delete whitespace while saving buffer. Possible values are `all'
   ;; to aggressively delete empty line and long sequences of whitespace,
   ;; `trailing' to delete only the whitespace at end of lines, `changed' to
   ;; delete only whitespace for changed lines or `nil' to disable cleanup.
   ;; The variable `global-spacemacs-whitespace-cleanup-modes' controls
   ;; which major modes have whitespace cleanup enabled or disabled
   ;; by default.
   ;; (default nil)
   dotspacemacs-whitespace-cleanup nil

   ;; If non-nil activate `clean-aindent-mode' which tries to correct
   ;; virtual indentation of simple modes. This can interfere with mode specific
   ;; indent handling like has been reported for `go-mode'.
   ;; If it does deactivate it here.
   ;; (default t)
   dotspacemacs-use-clean-aindent-mode t

   ;; Accept SPC as y for prompts if non-nil. (default nil)
   dotspacemacs-use-SPC-as-y nil

   ;; If non-nil shift your number row to match the entered keyboard layout
   ;; (only in insert state). Currently supported keyboard layouts are:
   ;; `qwerty-us', `qwertz-de' and `querty-ca-fr'.
   ;; New layouts can be added in `spacemacs-editing' layer.
   ;; (default nil)
   dotspacemacs-swap-number-row nil

   ;; Either nil or a number of seconds. If non-nil zone out after the specified
   ;; number of seconds. (default nil)
   dotspacemacs-zone-out-when-idle nil

   ;; Run `spacemacs/prettify-org-buffer' when
   ;; visiting README.org files of Spacemacs.
   ;; (default nil)
   dotspacemacs-pretty-docs nil

   ;; If nil the home buffer shows the full path of agenda items
   ;; and todos. If non-nil only the file name is shown.
   dotspacemacs-home-shorten-agenda-source nil

   ;; If non-nil then byte-compile some of Spacemacs files.
   dotspacemacs-byte-compile nil))

(defun dotspacemacs/user-env ()
  "Environment variables setup.
This function defines the environment variables for your Emacs session. By
default it calls `spacemacs/load-spacemacs-env' which loads the environment
variables declared in `~/.spacemacs.env' or `~/.spacemacs.d/.spacemacs.env'.
See the header of this file for more information."
  (spacemacs/load-spacemacs-env)
  )

(defun dotspacemacs/user-init ()
  "Initialization for user code:
This function is called immediately after `dotspacemacs/init', before layer
configuration.
It is mostly for variables that should be set before packages are loaded.
If you are unsure, try setting them in `dotspacemacs/user-config' first."

  ;; Open a fresh HTTP connection per download. Reusing an idle keep-alive
  ;; connection hung package installs forever on this network (the idle
  ;; connection to MELPA was silently dropped and Emacs has no timeout).
  (setq url-http-attempt-keepalives nil)

  ;; ~/.spacemacs is a symlink to ~/git/personalemacs/home/.spacemacs; open it without the
  ;; "follow link?" prompt every time (SPC f e d).
  (setq vc-follow-symlinks t)

  (defun my/quirky-directory ()
    "This repo's quirky/ folder (next to home/, where this file lives), or nil.
Resolved through the symlink, so whatever branch is checked out in
~/git/personalemacs is what runs."
    (let ((dir (expand-file-name
                "../quirky" (file-name-directory
                             (file-truename dotspacemacs-filepath)))))
      (unless (file-directory-p dir)
        (setq dir (expand-file-name "~/git/personalemacs/quirky")))
      (and (file-directory-p dir) dir)))

  ;; ---- Hollow Purple from the very first moment ---------------------------
  ;; The window appears before Spacemacs has loaded, and would show the home
  ;; screen while it does. Instead the cutscene (quirky/gojo-splash.el)
  ;; covers it from here on, held on its opening shot -- Gojo under the
  ;; stars, "Opening your workspace…" -- until the layout is built (see
  ;; "Every new window gets the layout"); then the attack plays and the
  ;; blast clears onto the workspace. Not when Emacs opens files, not for a
  ;; daemon (its windows come from emacsclient), and only at startup, not
  ;; when SPC f e R runs this function again. SPC q r starts a new Emacs, so
  ;; it is covered too.
  (defun my/startup-files-p ()
    "Non-nil if Emacs was started with files to open."
    (let ((args (cdr command-line-args))
          found)
      (while (and args (not found))
        (let ((arg (pop args)))
          (cond ((member arg '("-l" "--load" "-f" "--funcall" "--eval" "--execute"
                               "-L" "--directory" "--restart-emacs-desktop"))
                 (pop args))            ; that option's value, not a file
                ((string-match-p "\\`[-+]" arg))
                (t (setq found t)))))
      found))
  (defun my/startup-cover-check ()
    "Startup is over. If the config broke before the layout code was set up,
take the cover away so what went wrong shows."
    (unless (fboundp 'my/startup-layout)
      (gojo-splash-stop)))
  (when (and (display-graphic-p) (not (daemonp)) (not after-init-time)
             (not (my/startup-files-p)))
    (let ((dir (my/quirky-directory)))
      (when dir
        (add-to-list 'load-path dir)
        (when (require 'gojo-splash nil t)
          ;; Full size at once, rather than jumping to it under the cover
          ;; once the layout is built.
          (set-frame-parameter nil 'fullscreen 'maximized)
          (when (gojo-splash-start (selected-frame) nil 'hold)
            (add-hook 'window-setup-hook #'my/startup-cover-check))))))
  )

(defun dotspacemacs/user-config ()
  "Configuration for user code:
This function is called at the very end of Spacemacs startup, after layer
configuration.
Put your configuration code here, except for variables that should be set
before packages are loaded."

  ;; ---------------------------------------------------------------------
  ;; Markdown: formatted headings in the buffer + live preview on the right
  ;;   SPC m c P  toggle the preview pane (rendered with pandoc, shown in eww)
  ;;   SPC m T m  toggle hiding of markup characters (#, **, links, ...)
  ;; ---------------------------------------------------------------------
  ;; Note: while the preview is open it writes foo.html next to foo.md
  ;; (deleted again when you close the preview).
  (setq markdown-split-window-direction 'right    ; preview on the right half
        markdown-fontify-code-blocks-natively t)  ; syntax-colour ``` blocks
  (with-eval-after-load 'markdown-mode
    ;; Bigger headings for # / ## / ### (needs the :set function, hence customize).
    (customize-set-variable 'markdown-header-scaling t))

  ;; markdown-mode only refreshes the preview on save; re-render it whenever
  ;; you pause typing for half a second instead, without saving.
  (defvar-local my/markdown-preview-tick nil)
  (defun my/markdown-preview-refresh-on-idle ()
    (when (and (derived-mode-p 'markdown-mode)
               (bound-and-true-p markdown-live-preview-mode)
               (buffer-live-p markdown-live-preview-buffer)
               (not (eql my/markdown-preview-tick (buffer-chars-modified-tick))))
      (setq my/markdown-preview-tick (buffer-chars-modified-tick))
      (markdown-live-preview-export)))
  (run-with-idle-timer 0.5 t #'my/markdown-preview-refresh-on-idle)

  ;; ---------------------------------------------------------------------
  ;; LaTeX: live PDF preview beside the source, inline math previews
  ;;   SPC m L    toggle live preview: latexmk recompiles every time the file
  ;;              changes, the file auto-saves after 1 s idle, the PDF opens on
  ;;              the right and reloads itself; errors are underlined in place
  ;;   SPC m p a  toggle inline previews: equations render in the buffer when
  ;;              the cursor leaves them (on by default)
  ;;   SPC m b    one-off build          SPC m v  show PDF at the cursor (SyncTeX)
  ;;   In the PDF, C-mouse-1 jumps back to that line of the source.
  ;; TeX Live 2026 lives in ~/texlive/2026; its programs are linked into
  ;; ~/.local/bin. Add packages with `tlmgr install <name>`.
  ;; ---------------------------------------------------------------------
  ;; Reload the PDF whenever latexmk rewrites it.
  (add-hook 'pdf-view-mode-hook #'auto-revert-mode)

  ;; Inline previews (preview-auto, recommended settings from its README).
  (setq preview-protect-point t
        preview-locating-previews-message nil
        preview-leave-open-previews-visible t
        preview-auto-interval 0.1)
  (add-hook 'LaTeX-mode-hook
            (lambda ()
              (unless (and buffer-file-name
                           (string-suffix-p ".bbl" buffer-file-name))
                (preview-auto-mode 1))))

  ;; Keep texlab's diagnostics visible while the continuous build reports its own.
  (setq auctex-cont-latexmk-retained-flymake-backends
        '(eglot-flymake-backend lsp-diagnostics--flymake-backend))

  ;; latexmk only sees saved changes, so while live preview is on, auto-save
  ;; that buffer after 1 s idle (no other buffer is affected).
  (setq auto-save-visited-interval 1
        auto-save-visited-predicate
        (lambda () (bound-and-true-p auctex-cont-latexmk-mode)))
  (auto-save-visited-mode 1)

  (defun my/latex-live-preview ()
    "Toggle continuous compilation and show the PDF in a split once it exists."
    (interactive)
    (auctex-cont-latexmk-toggle)
    (when auctex-cont-latexmk-mode
      (let* ((buf (current-buffer))
             (pdf (expand-file-name (TeX-master-file "pdf")))
             (tries 0)
             (timer nil))
        (setq timer
              (run-with-timer
               0 1
               (lambda ()
                 (setq tries (1+ tries))
                 (cond ((not (buffer-live-p buf)) (cancel-timer timer))
                       ((file-exists-p pdf)
                        (cancel-timer timer)
                        (with-current-buffer buf (TeX-view)))
                       ((> tries 120) (cancel-timer timer)))))))))

  (dolist (mode '(latex-mode LaTeX-mode))
    (spacemacs/set-leader-keys-for-major-mode mode
      "L"  #'my/latex-live-preview
      "pa" #'preview-auto-mode))

  ;; ---- Org: Alt-Enter adds the new heading below ----------------------------
  ;; With the cursor at the start of a heading or list item (where j and k
  ;; leave it), Org's M-RET puts the new one *above*. In normal state it now
  ;; always goes below, and you're left in insert state to type it:
  ;; - a heading: after this one's notes and sub-headings, at the same level
  ;;   (the notes stay with their heading);
  ;; - a list item: after this item and its sub-items, never splitting it,
  ;;   with a [ ] box if this one has one.
  ;; (In insert state M-RET is still Spacemacs's major-mode leader: M-RET
  ;; M-RET there is Org's own.)
  (defun my/org-meta-return-below ()
    "New heading or list item below this one, then type it."
    (interactive)
    (cond ((save-excursion (beginning-of-line) (org-at-heading-p))
           (org-insert-heading-respect-content))
          ((org-at-item-p)
           (let ((checkbox (org-at-item-checkbox-p)))
             (end-of-line)
             (let ((org-M-RET-may-split-line '((default . nil))))
               (org-insert-item checkbox))))
          (t (call-interactively #'org-meta-return)))
    (evil-insert-state))
  (with-eval-after-load 'org
    (evil-define-key 'normal org-mode-map
      (kbd "M-RET") #'my/org-meta-return-below
      (kbd "<M-return>") #'my/org-meta-return-below))

  ;; ---- quirkyFeatures ---------------------------------------------------
  ;; Toys from this repo's quirky/ folder (`my/quirky-directory').
  (let ((quirky (my/quirky-directory)))
    (when quirky
      (add-to-list 'load-path quirky)
      ;; Cursed-spirit pet: saves feed it, arrow keys hurt it, hjkl it loves.
      (when (require 'cursed-gotchi nil t)
        (cursed-gotchi-mode 1)
        ;; Gojo's Hollow Purple, played over each new window while the
        ;; startup layout is built (see "Every new window gets the layout").
        (require 'gojo-splash nil t)
        (spacemacs/set-leader-keys
          "og" #'cursed-gotchi          ; SPC o g  show / hide the pet
          "oG" #'cursed-gotchi-status     ; SPC o G  vitals in the echo area
          "ot" #'cursed-gotchi-duck-talk)))) ; SPC o t  rubber duck (asks before sending)

  ;; Space Mono lacks box-drawing/block glyphs (U+2500-259F), used by Claude
  ;; Code's logo and other TUI art; borrow them from DejaVu Sans Mono so they
  ;; line up instead of falling back to some random font.
  (set-fontset-font t '(#x2500 . #x259F) (font-spec :family "DejaVu Sans Mono"))

  ;; ---- Claude Code (the CLI, inside Emacs) ------------------------------
  ;; Runs the `claude' CLI in a side window and lets it see/edit your buffers.
  ;; Lives under Spacemacs's "chat" menu, SPC a c:
  ;;   SPC a c c  start / reopen Claude for this project
  ;;   SPC a c t  show / hide the Claude window
  ;;   SPC a c p  send a prompt from the minibuffer
  ;;   SPC a c a  add the selected region to the prompt (@-mention)
  ;;   SPC a c r  resume a previous conversation
  ;;   SPC a c m  menu with everything else
  ;;   SPC a c g  gptel chat window (see below)
  (with-eval-after-load 'claude-code-ide
    (setq claude-code-ide-terminal-backend 'eat
          ;; Always size Claude's terminal to its window. The default keeps
          ;; the old row count when only a window's height changes, so with
          ;; several Claude windows open, a terminal ends up taller than its
          ;; window (prompt out of reach) or shorter (half the window black).
          ;; Its width check is also shared between sessions, so the second
          ;; Claude often missed even a width change. Read when the first
          ;; Claude starts: restart Emacs after changing it.
          claude-code-ide-prevent-reflow-glitch nil)
    (claude-code-ide-emacs-tools-setup))
  ;; Open the Claude terminal in insert state so arrows / Enter / typing go
  ;; to Claude instead of Vim. ESC goes to Claude too (stop a reply, close
  ;; /btw, cancel a menu), like in ansi-term; C-c C-j enters copy mode.
  (evil-set-initial-state 'eat-mode 'insert)

  ;; ---- Copy / paste in the Claude terminal -------------------------------
  ;; Insert state:  C-y, C-S-v, S-insert  paste into Claude
  ;; Anywhere:      drag                  selects (copies nothing yet)
  ;;                right-click           menu: Copy (if something is
  ;;                                      selected) / Paste "preview..."
  ;;                middle-click          does nothing (no surprise pastes)
  ;; Copy mode (C-c C-j, or C-S-c with nothing selected): the terminal
  ;; turns into plain read-only text, so
  ;;   v / V + motions + y   copy like Vim (goes to the system clipboard)
  ;;   p / P                 paste into Claude and go back to insert state
  ;;   i / a                 give the keyboard back to Claude
  ;; Same keys in every Emacs terminal: Claude (eat) and SPC ' (ansi-term).
  (defun my/eat-paste ()
    "Send the clipboard (latest kill) to the terminal as a real paste."
    (interactive)
    (cond ((bound-and-true-p eat-terminal) (eat-yank))
          ((derived-mode-p 'term-mode)
           (term-send-raw-string (current-kill 0))))
    (unless (evil-insert-state-p) (evil-insert-state)))

  ;; Claude redraws its screen all the time, so a drag's highlight is
  ;; often gone by the time you right-click. Keep the dragged text aside
  ;; (not on the clipboard) so the menu can still offer Copy.
  (defvar my/mouse-selection nil
    "(BUFFER . TEXT) of the last mouse drag in a terminal; nil after a key.")
  (defun my/note-mouse-selection (&rest _)
    (when (and (derived-mode-p 'eat-mode 'term-mode) (use-region-p))
      (setq my/mouse-selection
            (cons (current-buffer)
                  (filter-buffer-substring (region-beginning) (region-end))))))
  (advice-add 'mouse-set-region :after #'my/note-mouse-selection)
  (defun my/forget-mouse-selection ()
    (unless (and (mouse-event-p last-input-event)
                 (memq (event-basic-type last-input-event) '(mouse-1 mouse-3)))
      (setq my/mouse-selection nil)))
  (add-hook 'pre-command-hook #'my/forget-mouse-selection)

  (defun my/clipboard-preview ()
    "The text a paste would insert, as one short line, or nil."
    (let ((text (or (ignore-errors (gui-get-selection 'CLIPBOARD 'UTF8_STRING))
                    (car kill-ring))))
      (when (and (stringp text) (not (string-empty-p text)))
        (truncate-string-to-width
         (replace-regexp-in-string "\n" " \u23ce " (substring-no-properties text))
         40 nil nil "..."))))

  (defun my/term-mouse-menu (event)
    "Right-click in a terminal: a menu with Copy and Paste, nothing automatic."
    (interactive "e")
    (select-window (posn-window (event-start event)))
    (let* ((text (cond ((use-region-p)
                        (filter-buffer-substring (region-beginning) (region-end)))
                       ((eq (car my/mouse-selection) (current-buffer))
                        (cdr my/mouse-selection))))
           (preview (my/clipboard-preview))
           (items (delq nil
                        (append
                         (list (if text (cons "Copy" 'copy) "Copy (nothing selected)")
                               (if preview (cons (format "Paste  \"%s\"" preview) 'paste)
                                 "Paste (clipboard empty)"))
                         ;; Show / hide Claude and the explorer (ide-mode).
                         (and (fboundp 'my/ide-pane-items)
                              (cons "--" (my/ide-pane-items))))))
           (choice (x-popup-menu event (list "Terminal" (cons "" items)))))
      (pcase choice
        ('copy (unless (equal text (car kill-ring)) (kill-new text))
               (if (evil-visual-state-p) (evil-exit-visual-state) (deactivate-mark))
               (message "Copied %d characters" (length text)))
        ('paste (my/eat-paste))
        ((pred commandp) (call-interactively choice)))
      (setq my/mouse-selection nil)))

  ;; Dragging in Claude's terminal selects, like in ansi-term.
  (defun my/eat-setup ()
    (setq-local mouse-drag-copy-region nil)
    ;; Claude wraps its own lines. If Emacs wrapped a too-wide one as
    ;; well, it would take two rows and push the input box off screen.
    (setq-local truncate-lines t)
    ;; Claude's logo (▐▛███▜▌) is drawn with block glyphs from DejaVu Sans
    ;; Mono, 21px tall, but Space Mono rows are 27px, so every row of the
    ;; logo had a black stripe under it. Run the whole terminal in DejaVu
    ;; Sans Mono (same 10px width): rows fit the blocks and the logo is
    ;; solid. Other buffers keep Space Mono.
    (face-remap-add-relative 'default :family "DejaVu Sans Mono"))

  ;; Space Mono has no box-drawing characters (─ │ ┌ ▀ █...), so Emacs
  ;; borrowed them from a proportional font, 17px wide instead of 10.
  ;; Claude's input-box borders then wrapped onto a second row and pushed
  ;; the input line out of the window. Take them from a monospace font.
  (set-fontset-font t '(#x2500 . #x259F) (font-spec :family "DejaVu Sans Mono"))
  (add-hook 'eat-mode-hook #'my/eat-setup)

  ;; Half-black Claude window: once you scroll, eat stops keeping the
  ;; window lined up with the terminal, so it can start partway down
  ;; Claude's screen: the bottom of the chat on top, empty black below.
  ;; Never start a window below the top of the terminal's screen.
  ;; Scrolling up into real scrollback still works.
  (defun my/eat-keep-screen-in-view (window start)
    (with-current-buffer (window-buffer window)
      (when (and (bound-and-true-p eat-terminal)
                 (> start (eat-term-display-beginning eat-terminal)))
        (set-window-start window (eat-term-display-beginning eat-terminal) t))))
  (defun my/eat-setup-scroll ()
    (add-hook 'window-scroll-functions #'my/eat-keep-screen-in-view nil t))
  (add-hook 'eat-mode-hook #'my/eat-setup-scroll)

  ;; ---- Claude: a scroll bar and smooth scrolling ----------------------------
  ;; Claude's full-screen mode keeps the chat inside Claude: its Emacs buffer
  ;; only ever held one screen, with nothing to scroll. Claudes started from
  ;; Emacs run in classic mode instead (CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN,
  ;; which wins over a saved /tui fullscreen), so the whole chat is in the
  ;; buffer:
  ;;   - a scroll bar down the right of every window showing Claude: the
  ;;     thumb is where you are in the chat; drag it, or click above / below
  ;;   - wheel and touchpad scroll by pixels, not jumps of whole lines
  ;;     (`pixel-scroll-precision-mode', everywhere in Emacs)
  ;;   - C-s and copying reach the whole chat
  ;; Scrolled up, a window stays put while Claude writes (eat only follows
  ;; windows sitting at its cursor); typing takes it back to the bottom.
  ;; Running Claudes keep their mode until started again (SPC q r resumes
  ;; them in classic mode).
  (defun my/claude-classic-mode (fn &rest args)
    "Around claude-code-ide's start of a Claude: in classic mode."
    (let ((process-environment (cons "CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=1"
                                     process-environment)))
      (apply fn args)))
  (advice-add 'claude-code-ide--create-terminal-session :around #'my/claude-classic-mode)

  (defun my/claude-scroll-bar ()
    "In a Claude terminal: a scroll bar on the right of the windows it shows in."
    (when (my/claude-buffer-p (current-buffer))
      ;; Windows take these from their buffer when they show it.
      (setq-local vertical-scroll-bar 'right
                  scroll-bar-width 12)
      (dolist (win (get-buffer-window-list nil nil t))
        (set-window-scroll-bars win 12 'right))))
  (add-hook 'eat-mode-hook #'my/claude-scroll-bar)

  ;; Claude's panes get a plain mode line. Emacs works out where Claude's
  ;; cursor is on screen after each bit of Claude's output, and that rebuilt
  ;; Spacemacs's mode line every time: half the work of showing the output.
  (defface my/claude-mode-line-mark '((t :foreground "#d97757" :weight bold))
    "The ✻ on a Claude pane's mode line.")
  (defun my/claude-mode-line ()
    "In a Claude terminal: a plain mode line, its name (*claude-code[NAME]*)."
    (when (my/claude-buffer-p (current-buffer))
      (setq-local mode-line-format
                  '(" " (:propertize "✻" face my/claude-mode-line-mark)
                    " Claude · "
                    (:eval (replace-regexp-in-string
                            "\\`\\*claude-code\\[\\|\\]\\*\\'" "" (buffer-name)))))))
  (add-hook 'eat-mode-hook #'my/claude-mode-line)

  ;; The whole chat, not its last 128 KB, stays in the buffer.
  (setq eat-term-scrollback-size (* 4 1024 1024))
  (pixel-scroll-precision-mode 1)

  ;; Garbage collection: with Spacemacs's 100 MB threshold each one stops
  ;; Emacs for about half a second, every half minute or so while Claude
  ;; writes. Do it while you're idle (10 s) instead, once a quarter of that
  ;; has piled up, so it rarely lands while you type or drag.
  (defun my/gc-when-idle ()
    "Collect garbage if a quarter of `gc-cons-threshold' has piled up."
    (garbage-collect-maybe 4))
  ;; SPC q r (restart) saves your frames first, and for each one asks the
  ;; emacsclient that opened it for that client's first frame. When that
  ;; first frame has been closed since, the restart stopped with
  ;; "frameset-filter-params: Wrong type argument: frame-live-p". A closed
  ;; frame has nothing to save, so skip it.
  (defun my/restart-skip-closed-frame (fn current &rest rest)
    "Around `restart-emacs--record-tty-file': only for a client whose frame lives."
    (let ((client (cdr current)))
      (when (or (not (processp client))
                (frame-live-p (process-get client 'frame)))
        (apply fn current rest))))
  (advice-add 'restart-emacs--record-tty-file :around #'my/restart-skip-closed-frame)

  (defvar my/gc-idle-timer nil)
  (when (timerp my/gc-idle-timer) (cancel-timer my/gc-idle-timer))
  (setq my/gc-idle-timer (run-with-idle-timer 10 t #'my/gc-when-idle))

  ;; Only explicit copies (y, C-S-c, right-click > Copy) reach the clipboard.
  ;; Programs in the terminal can't put text there themselves: Claude
  ;; copied whatever you clicked or dragged over (e.g. its "Crunched for
  ;; 18s" status line) through an escape sequence that eat obeyed.
  (setq eat-enable-kill-from-terminal nil)

  (defun my/eat-follow-evil-state ()
    "Normal/visual state = read-only text you can yank from; insert = Claude."
    (when (and (derived-mode-p 'eat-mode) (bound-and-true-p eat-terminal))
      (if (evil-insert-state-p)
          (unless (bound-and-true-p eat--semi-char-mode) (eat-semi-char-mode))
        (when (bound-and-true-p eat--semi-char-mode) (eat-emacs-mode)))))
  (add-hook 'evil-insert-state-entry-hook #'my/eat-follow-evil-state)
  (add-hook 'evil-normal-state-entry-hook #'my/eat-follow-evil-state)

  ;; ---- j / k in Claude's menus ------------------------------------------
  ;; When Claude shows a pick-a-choice menu (the trust-folder prompt,
  ;; permission questions...), j / k move down / up like the arrow keys.
  ;; Everywhere else, e.g. typing in the chat box, they are plain letters.
  ;; A menu is recognised by its footer ("enter to confirm · esc to cancel").
  (defun my/claude-menu-p ()
    "Non-nil when the Claude terminal is showing a pick-a-choice menu."
    (and (bound-and-true-p eat-terminal)
         (save-excursion
           (goto-char (point-max))
           (skip-chars-backward " \t\n")
           (let ((end (point))
                 (case-fold-search t))
             (forward-line -2)
             (re-search-forward
              "enter to \\(?:confirm\\|select\\|continue\\)\\|esc to \\(?:cancel\\|exit\\)"
              end t)))))
  (defun my/eat-menu-down ()
    "In a Claude menu move down; otherwise type the key."
    (interactive)
    (eat-self-input 1 (if (my/claude-menu-p) 'down last-command-event)))
  (defun my/eat-menu-up ()
    "In a Claude menu move up; otherwise type the key."
    (interactive)
    (eat-self-input 1 (if (my/claude-menu-p) 'up last-command-event)))

  (defun my/eat-send-esc ()
    "Send ESC to Claude instead of leaving insert state."
    (interactive)
    (eat-term-send-string eat-terminal "\e"))

  (with-eval-after-load 'eat
    (evil-define-key '(insert normal visual) eat-mode-map
      [down-mouse-3] #'ignore
      [mouse-3]      #'my/term-mouse-menu
      [down-mouse-2] #'ignore
      [mouse-2]      #'ignore)
    (evil-define-key 'insert eat-mode-map
      ;; Claude needs ESC (stop a reply, close /btw); Vim would eat it.
      [escape]          #'my/eat-send-esc
      ;; Claude's own scrollback: C-end = "jump to bottom" (new messages),
      ;; C-home = top. Emacs had them as end/beginning-of-buffer.
      [C-end]           #'eat-self-input
      [C-home]          #'eat-self-input
      (kbd "C-c C-j")   #'evil-normal-state
      " "               #'my/term-space   ; SPC SPC SPC = the SPC menu
      (kbd "C-y")       #'my/eat-paste
      (kbd "C-S-v")     #'my/eat-paste
      (kbd "<S-insert>") #'my/eat-paste
      "j"               #'my/eat-menu-down
      "k"               #'my/eat-menu-up)
    (evil-define-key 'normal eat-mode-map
      "p" #'my/eat-paste
      "P" #'my/eat-paste))
  (with-eval-after-load 'term
    (evil-define-key '(insert normal visual) term-raw-map
      [down-mouse-3] #'ignore
      [mouse-3]      #'my/term-mouse-menu
      [down-mouse-2] #'ignore
      [mouse-2]      #'ignore)
    (evil-define-key 'insert term-raw-map
      (kbd "C-y")        #'my/eat-paste
      (kbd "C-S-v")      #'my/eat-paste
      (kbd "<S-insert>") #'my/eat-paste)
    (evil-define-key 'normal term-raw-map
      "p" #'my/eat-paste
      "P" #'my/eat-paste))

  ;; ---- ansi-term (SPC ') acts like a real terminal -----------------------
  ;; While typing (insert state), ESC and the usual control keys go to the
  ;; shell, so zsh's `set -o vi', C-r history search, C-w, C-a... and vim
  ;; work as they do in a normal terminal. Typing "fd" no longer leaves
  ;; insert state either.
  ;; Copying:
  ;;   mouse drag      selects and copies to the clipboard
  ;;   C-S-c           copies the selection, like Ctrl+Shift+C in a normal
  ;;                   terminal; with nothing selected it enters copy mode
  ;;   C-c C-j         Emacs copy mode: read-only text, hjkl / v / y like Vim
  ;;   i, a, C-c C-k   back to typing in the shell
  ;; Spacemacs menu while typing in the shell:
  ;;   SPC SPC SPC     (three quick spaces) opens the SPC menu, e.g. then
  ;;                   a c c to start Claude. The two spaces already sent
  ;;                   are erased again.  M-m opens it too.
  (defconst my/term-raw-keys
    '("C-a" "C-b" "C-d" "C-e" "C-f" "C-j" "C-k" "C-l" "C-n" "C-o" "C-p"
      "C-r" "C-s" "C-t" "C-u" "C-v" "C-w" "C-z")
    "Control keys sent straight to the shell in ansi-term's insert state.
C-c and C-x stay Emacs prefixes; C-g, C-h and C-y keep their Emacs jobs.")

  (defun my/term-send-esc ()
    "Send ESC to the shell (zsh vi mode, vim) instead of leaving insert state."
    (interactive)
    (term-send-raw-string "\e"))

  (defun my/term-follow-evil-state ()
    "Insert state = typing into the shell; normal state = read-only text."
    (when (and (derived-mode-p 'term-mode)
               (term-check-proc (current-buffer)))
      (if (evil-insert-state-p)
          (when (term-in-line-mode)
            ;; Back to the prompt first, or term would send the text
            ;; between the prompt and point to the shell as input.
            (goto-char (process-mark (get-buffer-process (current-buffer))))
            (term-char-mode))
        (when (term-in-char-mode)
          (term-line-mode)))))
  (add-hook 'evil-insert-state-entry-hook #'my/term-follow-evil-state)
  (add-hook 'evil-normal-state-entry-hook #'my/term-follow-evil-state)

  (defun my/term-setup ()
    "Mouse drags select (right-click > Copy copies); copy mode is read-only."
    (setq-local mouse-drag-copy-region nil)
    (setq-local term-line-mode-buffer-read-only t))
  ;; No `term-suppress-hard-newline' (obsolete since Emacs 27): with it on,
  ;; a line wider than the pane threw off term.el's idea of the cursor's
  ;; row, and zsh's prompt (clear to the end of the screen) then erased the
  ;; output above it. Copying doesn't need it: term marks the newlines it
  ;; adds to wrap a long line, and copies leave them out.
  (add-hook 'term-mode-hook #'my/term-setup)

  (with-eval-after-load 'evil-escape
    (add-to-list 'evil-escape-excluded-major-modes 'term-mode))

  ;; Terminal blue: Emacs's default (blue2) is near-invisible on a black
  ;; background, and ujelly leaves it alone. ansi-term (term-color-*),
  ;; Claude's eat (eat-term-color-*) and shell/compile output all inherit
  ;; these two faces, so lighten them once here.
  (defconst my/term-blue "#6fa8ff" "ANSI blue (color 4) in terminals.")
  (defconst my/term-bright-blue "#9cc4ff" "ANSI bright blue (color 12).")
  (with-eval-after-load 'ansi-color
    (set-face-attribute 'ansi-color-blue nil
                        :foreground my/term-blue :background my/term-blue)
    (set-face-attribute 'ansi-color-bright-blue nil
                        :foreground my/term-bright-blue
                        :background my/term-bright-blue))

  (defun my/term-copy ()
    "Copy the selection, like Ctrl+Shift+C in a normal terminal.
With nothing selected, switch to copy mode (read-only text: v, y, hjkl)."
    (interactive)
    (if (use-region-p)
        (let ((text (filter-buffer-substring (region-beginning) (region-end))))
          (unless (equal text (car kill-ring)) (kill-new text))
          (if (evil-visual-state-p) (evil-exit-visual-state) (deactivate-mark))
          (message "Copied %d characters" (length text)))
      (evil-normal-state)
      (message "Copy mode: v / V to select, y to copy, i to type again")))

  ;; Three quick spaces open the SPC menu in both terminals: ansi-term and
  ;; Claude's (eat), where SPC itself has to reach the program. A space
  ;; typed alone, or slower than 0.4 s apart, is just a space.
  (defvar my/term-space-count 0 "Quick spaces typed in a row in a terminal.")
  (defvar my/term-space-time 0 "When the last of those spaces was typed.")
  (defun my/term-send (string)
    "Send STRING to the program in this terminal (Claude's eat or ansi-term)."
    (if (bound-and-true-p eat-terminal)
        (eat-term-send-string eat-terminal string)
      (term-send-raw-string string)))
  (defun my/term-space ()
    "Send a space to the terminal; three quick ones open the SPC menu instead."
    (interactive)
    (let ((now (float-time)))
      (setq my/term-space-count (if (and (eq last-command 'my/term-space)
                                         (< (- now my/term-space-time) 0.4))
                                    (1+ my/term-space-count)
                                  1)
            my/term-space-time now)
      (if (< my/term-space-count 3)
          (my/term-send " ")
        (setq my/term-space-count 0)
        (my/term-send "\177\177")  ; erase the two spaces already sent
        (setq unread-command-events
              (listify-key-sequence (kbd dotspacemacs-emacs-leader-key))))))

  (with-eval-after-load 'term
    (evil-define-key 'insert term-raw-map
      [escape]        #'my/term-send-esc
      (kbd "C-c C-j") #'evil-normal-state
      " "             #'my/term-space
      (kbd dotspacemacs-emacs-leader-key) 'spacemacs-cmds)
    (dolist (key my/term-raw-keys)
      (evil-define-key 'insert term-raw-map (kbd key) #'term-send-raw))
    (evil-define-key '(insert normal visual) term-raw-map
      (kbd "C-S-c") #'my/term-copy)
    ;; Copy mode runs with term's line-mode keymap, `term-mode-map'.
    (evil-define-key '(normal visual) term-mode-map
      (kbd "C-S-c") #'my/term-copy)
    (evil-define-key 'normal term-mode-map
      "p"             #'my/eat-paste
      "P"             #'my/eat-paste
      (kbd "C-c C-k") #'evil-insert-state))
  ;; Ctrl+Shift+C copies in Claude's terminal too.
  (with-eval-after-load 'eat
    (evil-define-key '(insert normal visual) eat-mode-map
      (kbd "C-S-c") #'my/term-copy))

  ;; ---- SPC ' : the terminal in this window --------------------------------
  ;; SPC ' used to pop the terminal up across the whole bottom of the frame.
  ;; Now it takes over the window you're in (e.g. the half you just made
  ;; with SPC w - or SPC w /); SPC ' again goes back to what was there.
  ;; If the terminal is already showing in another window, it moves there.
  ;; From inside the terminal, use M-m ' (or SPC SPC SPC ').
  (defvar my/term-return-window nil
    "Window SPC ' jumped from to reach a terminal shown elsewhere.")
  (defun my/term-here ()
    "Show the terminal in the selected window, or go back from it."
    (interactive)
    (if (derived-mode-p 'term-mode)
        (if (window-live-p my/term-return-window)
            (select-window (prog1 my/term-return-window
                             (setq my/term-return-window nil)))
          (switch-to-prev-buffer))
      (setq my/term-return-window nil)
      (let* ((buf (get-buffer "*Default-ansi-term-1*"))
             (win (and buf (get-buffer-window buf))))
        (cond (win (setq my/term-return-window (selected-window))
                   (select-window win))
              ((and buf (get-buffer-process buf)) (switch-to-buffer buf))
              (t (when buf (kill-buffer buf))
                 (ansi-term (or (bound-and-true-p shell-pop-term-shell)
                                shell-file-name)
                            "Default-ansi-term-1")))
        (evil-insert-state))))
  (spacemacs/set-leader-keys "'" #'my/term-here)

  ;; New windows open side by side, not top/bottom, while the monitor is
  ;; landscape (wider than tall). Only affects windows Emacs picks itself;
  ;; SPC w - still splits top/bottom when you ask for it.
  (defun my/split-window-by-monitor (&optional window)
    (let* ((area (frame-monitor-workarea))
           (split-height-threshold (if (> (nth 2 area) (nth 3 area))
                                       nil
                                     split-height-threshold)))
      (split-window-sensibly window)))
  (setq split-window-preferred-function #'my/split-window-by-monitor)

  ;; ---- git views (git/view.sh) --------------------------------------------
  ;; git last / since / unpushed / staged / summary save their output in
  ;; /tmp/git-view/ and open it here, each in a window (frame) of its own,
  ;; maximized, kept out of the Spacemacs layouts (SPC l). q closes it.
  ;; A diff is dressed like VS Code's: see "git views: a diff like VS Code's".
  (defun my/view-frame (name &rest params)
    "A new window (frame) called NAME, maximized, with one window in it, for
a git view or a 3-way merge. It stays out of the Spacemacs layouts (SPC l)
and never gets the startup layout. PARAMS: more frame parameters, as
\(PARAM . VALUE) pairs. Nil when there's no graphical display to open on."
    (when-let ((gui (if (display-graphic-p) (selected-frame)
                      (cl-find-if #'display-graphic-p (frame-list)))))
      (let ((frame (with-selected-frame gui
                     (let ((persp-init-new-frame-behaviour-override 'persp-ignore))
                       (make-frame `((name . ,name) (my/laid-out . t)
                                     (fullscreen . maximized) ,@params))))))
        (with-selected-frame frame
          (let ((ignore-window-parameters t))
            (delete-other-windows)))
        frame)))

  (defun my/git-view-quit ()
    "Close this git view, and its window if it opened in one of its own."
    (interactive)
    (let ((frame (selected-frame)))
      (if (not (frame-parameter frame 'my/git-view))
          (quit-window t)
        (kill-buffer)
        (when (frame-live-p frame)
          (condition-case nil (delete-frame frame)
            (error (quit-window))))))) ; the last window: keep it

  (defvar-local my/git-view-info nil
    "In a git view: what its diff compares, a plist from git/view.sh:
:name   the command: unpushed, staged, last-3, since-yesterday...
:range  its commits, as A..B (none for staged)
:base   the commit the diff starts from (before)
:new    what it ends at (after): \"worktree\" (your files now, edits
        included), \"index\" (staged) or a commit.")

  (defun my/git-view-open (file root &optional info)
    "Show git view FILE read-only, in a window of its own. ROOT is the repo,
so RET in a diff opens the real file. INFO: `my/git-view-info'."
    (setq info (cl-loop for (k v) on info by #'cddr  ; view.sh's "": none
                        unless (member v '("" nil)) append (list k v)))
    (let ((buf (find-file-noselect file))
          (frame (and (not noninteractive)
                      (my/view-frame (format "git %s · %s"
                                             (or (plist-get info :name) (file-name-base file))
                                             (file-name-nondirectory (directory-file-name root)))
                                     '(my/git-view . t)))))
      (with-current-buffer buf
        (setq default-directory (file-name-as-directory root))
        (read-only-mode 1)
        (evil-local-set-key 'normal "q" #'my/git-view-quit)
        (when (derived-mode-p 'diff-mode)
          (setq my/git-view-info info)
          ;; The bars and colours say it all: no · for spaces, $ at line ends.
          (when (bound-and-true-p whitespace-mode) (whitespace-mode -1))
          (setq-local whitespace-style nil)
          (evil-local-set-key 'normal "s" #'my/git-view-side-by-side)
          (evil-local-set-key 'normal "r" #'my/git-view-toggle-raw)
          (condition-case err
              (my/git-view-dress)
            (error (message "git view: showing the plain diff (%s)"
                            (error-message-string err))))))
      (when frame (select-frame frame))
      (switch-to-buffer buf)
      (select-frame-set-input-focus (selected-frame))))

  ;; diff-mode keys in Vim's normal state (it had only TAB).
  (with-eval-after-load 'diff-mode
    (evil-define-key 'normal diff-mode-map
      (kbd "TAB")       #'diff-hunk-next
      (kbd "<backtab>") #'diff-hunk-prev
      "}"               #'diff-file-next
      "{"               #'diff-file-prev
      (kbd "RET")       #'diff-goto-source))

  ;; ---- git views: a diff like VS Code's -----------------------------------
  ;; A diff from git unpushed / staged / last / since shows:
  ;;   - on top, a summary: what is compared with what (before → after), the
  ;;     commits in it (pushed or not), and each file (click to go there)
  ;;   - a bar over each file: A added, M changed, D deleted, R renamed, how
  ;;     many lines, where its changes stand, and buttons: ↗ Open, ⇄ Side by side
  ;;   - a bar over each change (hunk): which lines, in which function, and
  ;;     where they stand: the commit, and whether it's pushed
  ;;   - line numbers down the left (before, after) and a mark on each added
  ;;     line, coloured by where it stands:
  ;;       ✓ on GitHub (green)   ↑ committed, not pushed (blue)
  ;;       ✎ not committed (amber)   + staged (purple)
  ;;     (git blame of the added lines; "pushed" is as of the last fetch)
  ;;   - green behind added lines, red behind removed, brighter on the words
  ;;     that changed
  ;; Keys: s side by side (Ediff, this file before | after), r the raw diff
  ;; and back, TAB / S-TAB, } / {, RET as before, q close.
  (defconst my/git-view-wheres
    '((pushed   "✓ on GitHub"     "#73c991"
                "Committed and pushed: GitHub has it (as of the last fetch).")
      (unpushed "↑ not pushed"    "#4a9eff"
                "Committed here, not on GitHub yet: git push sends it.")
      (local    "● committed"     "#4a9eff"
                "Committed. This repo has no remote, so nothing is pushed.")
      (edit     "✎ not committed" "#e2c08d"
                "An edit in your files, not committed yet.")
      (staged   "+ staged"        "#b892f5"
                "Staged (git add-ed): it goes in the next commit."))
    "Where a changed line stands: (WHERE LABEL COLOUR HELP).")

  (defface my/git-view-file-bar
    '((t :background "#252a35" :foreground "#d7dae0" :extend t))
    "The bar over each file in a git view.")
  (defface my/git-view-hunk-bar
    '((t :background "#1a1e26" :foreground "#8b95a7" :extend t))
    "The bar over each change in a git view.")
  (defface my/git-view-summary
    '((t :background "#14171d" :foreground "#c5cad3" :extend t))
    "The summary on top of a git view.")

  (defvar-local my/git-view-files nil
    "In a git view: its files, from `my/git-view-parse', with where their
lines stand (`my/git-view-file-wheres').")
  (defvar-local my/git-view-overlays nil
    "In a git view: the overlays that dress it.")
  (defvar-local my/git-view-unpushed nil
    "In a git view: `my/git-view-unpushed' for its commits.")
  (defvar-local my/git-view-raw nil
    "In a git view: non-nil while it shows the raw diff (r).")

  (defconst my/git-view-hunk-re
    "^@@ -\\([0-9]+\\)\\(?:,[0-9]+\\)? \\+\\([0-9]+\\)\\(?:,\\([0-9]+\\)\\)? @@ ?\\(.*\\)$"
    "A change's @@ line: old start, new start, new length, the text after.")

  (defun my/git-view-parse ()
    "The files in this diff, one plist each:
:beg :head-end   where its `diff --git' line starts, and its first change
                 (or the next file, when it has no change: binary, renamed)
:old :new        its paths before and after
:status          \"M\" changed, \"A\" added, \"D\" deleted, \"R\" renamed,
                 \"B\" binary
:plus :minus     lines added and removed
:hunks           its changes, one plist each: :beg :end (the @@ line),
                 :old-start :new-start :new-len, :func (after the @@),
                 :added (new line numbers of its + lines), :plus :minus"
    (save-excursion
      (goto-char (point-min))
      (let (files file hunk added (plus 0) (minus 0) (old-line 0) (new-line 0))
        (cl-labels
            ((end-hunk ()
               (when hunk
                 (setq hunk (append hunk (list :added (nreverse added)
                                               :plus plus :minus minus)))
                 (setq file (plist-put file :plus (+ plus (plist-get file :plus))))
                 (setq file (plist-put file :minus (+ minus (plist-get file :minus))))
                 (setq file (plist-put file :hunks (cons hunk (plist-get file :hunks))))
                 (setq hunk nil added nil plus 0 minus 0)))
             (end-file ()
               (end-hunk)
               (when file
                 (setq file (plist-put file :hunks (nreverse (plist-get file :hunks))))
                 (unless (plist-get file :head-end)
                   (setq file (plist-put file :head-end (point))))
                 (push file files)
                 (setq file nil))))
          (while (not (eobp))
            (let ((bol (point)) (eol (line-end-position)))
              (cond
               ((looking-at "diff --git a/\\(.*\\) b/\\(.*\\)$")
                (end-file)
                (setq file (list :beg bol :head-end nil
                                 :old (match-string-no-properties 1)
                                 :new (match-string-no-properties 2)
                                 :status "M" :plus 0 :minus 0 :hunks nil)))
               ((null file))                ; the summary on top
               ((looking-at my/git-view-hunk-re)
                (end-hunk)
                (unless (plist-get file :head-end)
                  (setq file (plist-put file :head-end bol)))
                (setq old-line (string-to-number (match-string 1))
                      new-line (string-to-number (match-string 2))
                      hunk (list :beg bol :end eol :old-start old-line :new-start new-line
                                 :new-len (if (match-beginning 3)
                                              (string-to-number (match-string 3))
                                            1)
                                 :func (string-trim (match-string-no-properties 4)))))
               ((null hunk)                 ; the file's header lines
                (cond ((looking-at "new file mode") (setq file (plist-put file :status "A")))
                      ((looking-at "deleted file mode") (setq file (plist-put file :status "D")))
                      ((looking-at "Binary files ") (setq file (plist-put file :status "B")))
                      ((looking-at "rename from \\(.*\\)$")
                       (setq file (plist-put file :old (match-string-no-properties 1))))
                      ((looking-at "rename to \\(.*\\)$")
                       (setq file (plist-put (plist-put file :status "R")
                                             :new (match-string-no-properties 1))))))
               ((eq (char-after) ?+) (push new-line added) (cl-incf plus) (cl-incf new-line))
               ((eq (char-after) ?-) (cl-incf minus) (cl-incf old-line))
               ((eq (char-after) ?\\))      ; \ No newline at end of file
               (t (cl-incf old-line) (cl-incf new-line))))
            (forward-line 1))
          (end-file))
        (nreverse files))))

  (defun my/git-view-runs (lines)
    "Line numbers LINES, in order, as (FIRST . LAST) runs."
    (let (runs)
      (dolist (n lines)
        (if (and runs (= n (1+ (cdar runs))))
            (setcdr (car runs) n)
          (push (cons n n) runs)))
      (nreverse runs)))

  (defun my/git-view-blame (root rev path lines)
    "Who wrote LINES (line numbers) of PATH in REV, or in your files as they
are now when REV is nil: a hash table from line number to (HASH . SUBJECT).
The hash is all zeros for a line not committed yet."
    (let ((table (make-hash-table))
          (subjects (make-hash-table :test #'equal))
          hash)
      (when lines
        (let ((default-directory (file-name-as-directory root)))
          (with-temp-buffer
            (when (eql 0 (apply #'process-file "git" nil '(t nil) nil "blame" "--porcelain"
                                (append (cl-mapcan (lambda (r) (list "-L" (format "%d,%d" (car r) (cdr r))))
                                                   (my/git-view-runs lines))
                                        (and rev (list rev))
                                        (list "--" path))))
              (goto-char (point-min))
              (while (not (eobp))
                (cond ((looking-at "\\([0-9a-f]\\{40,64\\}\\) [0-9]+ \\([0-9]+\\)")
                       (setq hash (match-string 1))
                       (puthash (string-to-number (match-string 2)) hash table))
                      ((looking-at "summary \\(.*\\)")
                       (puthash hash (match-string 1) subjects)))
                (forward-line 1))
              (maphash (lambda (n h) (puthash n (cons h (gethash h subjects)) table))
                       table)))))
      table))

  (defun my/git-view-unpushed (root tip)
    "The commits in TIP's history that no remote has (as of the last fetch),
a hash table of full hashes; :no-remote when the repo has no remote."
    (if (null (my/git-lines root "remote"))
        :no-remote
      (let ((set (make-hash-table :test #'equal)))
        (dolist (h (my/git-lines root "rev-list" tip "--not" "--remotes"))
          (puthash h t set))
        set)))

  (defun my/git-view-where (hash unpushed)
    "Where a line from commit HASH stands: `edit' (all zeros: not committed),
`local' (UNPUSHED is :no-remote), `unpushed' (in UNPUSHED) or `pushed'."
    (cond ((null hash) nil)
          ((string-match-p "\\`0+\\'" hash) 'edit)
          ((eq unpushed :no-remote) 'local)
          ((gethash hash unpushed) 'unpushed)
          (t 'pushed)))

  (defun my/git-view-file-wheres (file root new unpushed)
    "FILE (from `my/git-view-parse') with where its added lines stand. NEW
is `my/git-view-info's :new. Adds :lines, a hash table from new line
number to (WHERE HASH SUBJECT), and :wheres on each change (and on the
file): its distinct (WHERE HASH SUBJECT), in order."
    (let* ((staged (equal new "index"))
           (rev (unless (member new '("worktree" "index")) new))
           (all (cl-mapcan (lambda (h) (copy-sequence (plist-get h :added)))
                           (plist-get file :hunks)))
           (blame (and all (not staged)
                       (member (plist-get file :status) '("M" "A" "R"))
                       (my/git-view-blame root rev (plist-get file :new) all)))
           (table (make-hash-table))
           (file-wheres nil))
      (dolist (n all)
        (puthash n (cond (staged (list 'staged nil nil))
                         ((and blame (gethash n blame))
                          (let ((b (gethash n blame)))
                            (list (my/git-view-where (car b) unpushed) (car b) (cdr b))))
                         (t (list nil nil nil)))
                 table))
      (cl-flet ((distinct (lines)
                  (let (seen)
                    (dolist (n lines)
                      (let ((w (gethash n table)))
                        (when (and (car w) (not (member w seen)))
                          (push w seen))))
                    (nreverse seen))))
        (setq file (plist-put file :lines table))
        (setq file (plist-put file :hunks
                              (mapcar (lambda (h)
                                        (let ((ws (distinct (plist-get h :added))))
                                          (dolist (w ws)
                                            (unless (member w file-wheres) (push w file-wheres)))
                                          (append h (list :wheres ws))))
                                      (plist-get file :hunks))))
        (plist-put file :wheres (nreverse file-wheres)))))

  (defun my/git-view-under (string face)
    "STRING with FACE under its own colours: a bar's background that keeps
the labels on it coloured."
    (let ((s (copy-sequence string)))
      (add-face-text-property 0 (length s) face t s)
      s))

  (defun my/git-view-pill (where &optional detail)
    "WHERE (`pushed'...) as a coloured label, with DETAIL after it."
    (when-let ((w (assq where my/git-view-wheres)))
      (concat (propertize (format " %s " (nth 1 w))
                          'face `(:background ,(nth 2 w) :foreground "#111111" :weight bold)
                          'help-echo (nth 3 w))
              (and detail (concat " " detail)))))

  (defun my/git-view-where-pills (wheres &optional with-commits)
    "WHERES, (WHERE HASH SUBJECT)s, as labels. With WITH-COMMITS, a label
for each commit (its hash and subject), else one per kind of WHERE."
    (if with-commits
        (mapconcat (lambda (w)
                     (my/git-view-pill
                      (car w)
                      (and (nth 1 w) (not (eq (car w) 'edit))
                           (propertize (format "%s %s" (substring (nth 1 w) 0 7)
                                               (truncate-string-to-width (or (nth 2 w) "") 40 nil nil "…"))
                                       'face 'default))))
                   (seq-take wheres 3) "  ")
      (mapconcat #'my/git-view-pill (delete-dups (mapcar #'car wheres)) " ")))

  (defun my/git-view-status (status)
    "A file's STATUS letter, coloured as VS Code does."
    (propertize (format " %s " status)
                'face `(:foreground ,(pcase status ("A" "#73c991") ("D" "#f2545b")
                                            ("R" "#4a9eff") ("B" "#8b95a7") (_ "#e2c08d"))
                                    :weight bold)
                'help-echo (pcase status ("A" "added") ("D" "deleted") ("R" "renamed")
                                  ("B" "binary") (_ "changed"))))

  (defun my/git-view-path (file)
    "FILE's path, old → new when it was renamed."
    (if (equal (plist-get file :status) "R")
        (format "%s → %s" (plist-get file :old) (plist-get file :new))
      (plist-get file :new)))

  (defun my/git-view-counts (plus minus)
    "+PLUS −MINUS, in green and red."
    (concat (propertize (format "+%d" plus) 'face '(:foreground "#73c991" :weight bold))
            " "
            (propertize (format "−%d" minus) 'face '(:foreground "#f2545b" :weight bold))))

  (defun my/git-view-button (label help fn &optional header)
    "LABEL as a button that runs FN (no arguments) on a click."
    (my/merge-button label '(:background "#3a4150" :foreground "#e6e9ef") help
                     (lambda (_event) (interactive "e") (funcall fn))
                     header))

  (defun my/git-view-rev-label (root rev)
    "Commit REV in words: the branch on it (origin/develop) and its short
hash, or its short hash and subject."
    (let* ((names (seq-remove (lambda (n) (string-suffix-p "/HEAD" n))
                              (my/git-lines root "for-each-ref" "--points-at" rev
                                            "--format=%(refname:short)"
                                            "refs/remotes" "refs/heads")))
           (short (car (my/git-lines root "rev-parse" "--short" rev))))
      (if names
          (format "%s @ %s" (car names) short)
        (format "%s %s" short
                (truncate-string-to-width
                 (or (car (my/git-lines root "log" "-1" "--format=%s" rev)) "") 40 nil nil "…")))))

  (defun my/git-view-summary (info root files unpushed)
    "The summary on top of a git view: what is compared, its commits, its files."
    (let* ((name (or (plist-get info :name) "diff"))
           (new (or (plist-get info :new) "worktree"))
           (base (plist-get info :base))
           (branch (or (car (my/git-lines root "branch" "--show-current")) "detached"))
           (commits (and (plist-get info :range)
                         (my/git-lines root "log" "-30" "--format=%H%x1f%h%x1f%s%x1f%cr"
                                       (plist-get info :range))))
           (plus (apply #'+ 0 (mapcar (lambda (f) (plist-get f :plus)) files)))
           (minus (apply #'+ 0 (mapcar (lambda (f) (plist-get f :minus)) files)))
           (width (min 60 (apply #'max 10 (mapcar (lambda (f) (length (my/git-view-path f))) files))))
           (dim '(:foreground "#8b95a7")))
      (concat
       "\n"
       (propertize (format "  git %s" name) 'face '(:weight bold :height 1.3))
       (propertize (format "   %s · %s\n\n" (file-name-nondirectory (directory-file-name root)) branch)
                   'face dim)
       (when base
         (concat (propertize "  before  " 'face dim)
                 (propertize (my/git-view-rev-label root base) 'face 'bold)
                 (if (equal (my/git-lines root "branch" "-r" "--contains" base) nil)
                     (propertize "  (not on GitHub)" 'face dim)
                   (propertize "  (on GitHub)" 'face dim))
                 "\n"
                 (propertize "  after   " 'face dim)
                 (propertize (pcase new
                               ("worktree" "your files now, with the edits not committed yet")
                               ("index" "what's staged: what the next commit will hold")
                               (_ (my/git-view-rev-label root new)))
                             'face 'bold)
                 "\n\n"))
       (when commits
         (concat
          (propertize (format "  %d commit%s\n" (length commits) (if (cdr commits) "s" ""))
                      'face 'bold)
          (mapconcat (lambda (line)
                       (pcase-let ((`(,hash ,short ,subject ,ago) (split-string line "\x1f")))
                         (format "    %s  %s  %s %s\n"
                                 (my/git-view-pill (if (eq unpushed :no-remote) 'local
                                                     (if (and (hash-table-p unpushed) (gethash hash unpushed))
                                                         'unpushed 'pushed)))
                                 (propertize short 'face '(:foreground "#e2c08d"))
                                 subject (propertize (format "(%s)" ago) 'face dim))))
                     commits "")
          "\n"))
       (propertize (format "  %d file%s  " (length files) (if (cdr files) "s" "")) 'face 'bold)
       (my/git-view-counts plus minus) "\n"
       (mapconcat
        (lambda (f)
          (let ((beg (plist-get f :beg)))
            (concat "   " (my/git-view-status (plist-get f :status)) " "
                    (propertize (truncate-string-to-width (my/git-view-path f) width nil ?\s "…")
                                'mouse-face 'highlight 'pointer 'hand
                                'help-echo "Go to this file"
                                'keymap (let ((map (make-sparse-keymap)))
                                          (define-key map [mouse-1]
                                                      (lambda () (interactive) (goto-char beg) (recenter 0)))
                                          map))
                    "  " (my/git-view-counts (plist-get f :plus) (plist-get f :minus))
                    "   " (my/git-view-where-pills (plist-get f :wheres))
                    "\n")))
        files "")
       "\n"
       (propertize "  marks  " 'face dim)
       (mapconcat (lambda (w) (concat (propertize "▌" 'face `(:foreground ,(nth 2 w)))
                                      (propertize (nth 1 w) 'face dim)))
                  (seq-remove (lambda (w) (eq (car w) 'local)) my/git-view-wheres) "   ")
       (propertize "   (left of each added line)\n" 'face dim)
       (propertize "  keys   TAB / S-TAB next / previous change · } / { file · RET open the line in your file\n         s side by side (this file, before | after) · r raw diff · q close\n"
                   'face dim)
       "\n")))

  (defun my/git-view-file-bar (file)
    "The bar over FILE, from `my/git-view-files'."
    (concat
     "\n"
     (my/git-view-under
      (concat " ▾" (my/git-view-status (plist-get file :status))
              (propertize (my/git-view-path file) 'face '(:weight bold :foreground "#ffffff"))
              "   " (my/git-view-counts (plist-get file :plus) (plist-get file :minus))
              "   " (my/git-view-where-pills (plist-get file :wheres))
              "    "
              (my/git-view-button "↗ Open" "Open this file"
                                  (lambda () (my/git-view-visit file nil)))
              " "
              (my/git-view-button "⇄ Side by side" "This file before | after, side by side (s)"
                                  (lambda () (my/git-view-side-by-side file)))
              "\n")
      'my/git-view-file-bar)))

  (defun my/git-view-hunk-bar (file hunk i n)
    "The bar over HUNK, the Ith of FILE's N changes."
    (let* ((start (plist-get hunk :new-start))
           (len (plist-get hunk :new-len))
           (added (plist-get hunk :added)))
      (my/git-view-under
       (concat
        (format "  ⋯ change %d of %d · " i n)
        (cond ((zerop len) (format "lines removed after line %d" start))
              ((= len 1) (format "line %d" start))
              (t (format "lines %d–%d" start (+ start len -1))))
        (let ((func (plist-get hunk :func)))
          (if (string-empty-p func) "" (format " · in %s" (truncate-string-to-width func 50 nil nil "…"))))
        (format " · +%d −%d   " (plist-get hunk :plus) (plist-get hunk :minus))
        (if added (my/git-view-where-pills (plist-get hunk :wheres) t) "")
        "   "
        (my/git-view-button "↗ Open" "Open your file at this change"
                            (lambda () (my/git-view-visit file (or (car added) start)))))
       'my/git-view-hunk-bar)))

  (defun my/git-view-gutter (file hunk digits)
    "Line numbers (before, after) and marks left of HUNK's lines."
    (save-excursion
      (goto-char (plist-get hunk :end))
      (forward-line 1)
      (let ((old (plist-get hunk :old-start))
            (new (plist-get hunk :new-start))
            (lines (plist-get file :lines))
            (fmt (format "%%%ds %%%ds" digits digits)))
        (while (and (not (eobp)) (not (looking-at "@@ \\|diff --git ")))
          (let* ((c (char-after))
                 (text (pcase c
                         (?+ (prog1 (format fmt "" new) (cl-incf new)))
                         (?- (prog1 (format fmt old "") (cl-incf old)))
                         (?\\ (format fmt "" ""))
                         (_ (prog1 (format fmt old new) (cl-incf old) (cl-incf new)))))
                 (where (and (eq c ?+) (car (gethash (1- new) lines))))
                 (colour (nth 2 (assq where my/git-view-wheres)))
                 (ov (make-overlay (point) (point))))
            (overlay-put ov 'before-string
                         (propertize " " 'display
                                     `((margin left-margin)
                                       ,(concat (propertize text 'face
                                                            (pcase c
                                                              (?+ '(:inherit line-number :foreground "#8fdca5"))
                                                              (?- '(:inherit line-number :foreground "#f09a9f"))
                                                              (_ 'line-number)))
                                                (if colour (propertize "▌" 'face `(:foreground ,colour)) " ")))))
            (push ov my/git-view-overlays))
          (forward-line 1)))))

  (defun my/git-view-faces ()
    "This diff's colours, like VS Code's dark theme: green behind added
lines, red behind removed, brighter on the words that changed."
    (dolist (r '((diff-added :background "#1d3a28" :extend t)
                 (diff-removed :background "#3f1d22" :extend t)
                 (diff-indicator-added :foreground "#4ec36a" :weight bold)
                 (diff-indicator-removed :foreground "#f2545b" :weight bold)
                 (diff-refine-added :background "#2c6e3f" :foreground "#f0fff0")
                 (diff-refine-removed :background "#7d2a32" :foreground "#ffecec")))
      (face-remap-add-relative (car r) (cdr r))))

  (defun my/git-view-dress ()
    "Dress this git view's diff like VS Code's: see the notes above
`my/git-view-wheres'."
    (mapc #'delete-overlay my/git-view-overlays)
    (setq my/git-view-overlays nil)
    (setq-local diff-refine 'font-lock)
    (unless my/git-view-files       ; once: blame isn't free
      (let* ((info my/git-view-info)
             (root default-directory)
             (new (or (plist-get info :new) "worktree"))
             (unpushed (unless (equal new "index")
                         (my/git-view-unpushed
                          root (if (member new '("worktree" "index")) "HEAD" new)))))
        (setq-local my/git-view-unpushed unpushed)
        (setq my/git-view-files
              (mapcar (lambda (f) (my/git-view-file-wheres f root new unpushed))
                      (my/git-view-parse)))))
    (when my/git-view-files
      (my/git-view-faces)
      (let* ((files my/git-view-files)
             (last-line (save-excursion (goto-char (point-max))
                                        (line-number-at-pos)))
             (digits (max 3 (length (number-to-string last-line))))
             (first (plist-get (car files) :beg))
             (top (make-overlay (point-min) first)))
        ;; Over view.sh's # lines; before the first file when there are none.
        (overlay-put top (if (> first (point-min)) 'display 'before-string)
                     (my/git-view-under (my/git-view-summary my/git-view-info default-directory files
                                                             my/git-view-unpushed)
                                        'my/git-view-summary))
        (push top my/git-view-overlays)
        (dolist (f files)
          (let ((ov (make-overlay (plist-get f :beg) (plist-get f :head-end)))
                (hunks (plist-get f :hunks)))
            (overlay-put ov 'display (my/git-view-file-bar f))
            (push ov my/git-view-overlays)
            (cl-loop for h in hunks for i from 1 do
                     (let ((hov (make-overlay (plist-get h :beg) (plist-get h :end))))
                       (overlay-put hov 'display (my/git-view-hunk-bar f h i (length hunks)))
                       (push hov my/git-view-overlays))
                     (my/git-view-gutter f h digits))))
        (setq left-margin-width (+ 2 (* 2 digits)))
        (setq header-line-format
              (list " "
                    (propertize (format "git %s" (or (plist-get my/git-view-info :name) "diff"))
                                'face 'bold)
                    (format " │ %d file%s " (length files) (if (cdr files) "s" ""))
                    (my/git-view-button "◀ file" "Previous file ({)"
                                        (lambda () (diff-file-prev)) 'header)
                    " "
                    (my/git-view-button "file ▶" "Next file (})"
                                        (lambda () (diff-file-next)) 'header)
                    " "
                    (my/git-view-button "◀ change" "Previous change (S-TAB)"
                                        (lambda () (diff-hunk-prev)) 'header)
                    " "
                    (my/git-view-button "change ▶" "Next change (TAB)"
                                        (lambda () (diff-hunk-next)) 'header)
                    " │ "
                    (my/git-view-button "r raw" "The raw diff, and back (r)"
                                        #'my/git-view-toggle-raw 'header)
                    " "
                    (my/git-view-button "✕ close" "Close this view (q)"
                                        #'my/git-view-quit 'header)))
        (dolist (w (get-buffer-window-list nil nil t))
          (set-window-buffer w (current-buffer))))))  ; the margin shows

  (defun my/git-view-toggle-raw ()
    "Show the git view's raw diff, or dress it again."
    (interactive)
    (setq my/git-view-raw (not my/git-view-raw))
    (if (not my/git-view-raw)
        (my/git-view-dress)
      (mapc #'delete-overlay my/git-view-overlays)
      (setq my/git-view-overlays nil
            left-margin-width 0
            header-line-format nil)
      (dolist (w (get-buffer-window-list nil nil t))
        (set-window-buffer w (current-buffer)))))

  (defun my/git-view-file-at-point ()
    "The file (from `my/git-view-files') the cursor is in, else the first."
    (or (car (last (seq-filter (lambda (f) (<= (plist-get f :beg) (point)))
                               my/git-view-files)))
        (car my/git-view-files)
        (user-error "No file in this view")))

  (defun my/git-view-visit (file line)
    "Open FILE's path in your files, at LINE if given, beside the view."
    (let ((path (expand-file-name (plist-get file :new) default-directory)))
      (unless (file-exists-p path)
        (user-error "%s isn't in your files now" (plist-get file :new)))
      (find-file-other-window path)
      (when line
        (goto-char (point-min))
        (forward-line (1- line)))))

  (defun my/git-view-rev-buffer (root rev path label)
    "A read-only buffer of PATH as it is in REV (\"\" for the staged copy,
nil for none: empty), named with LABEL; empty if PATH isn't there."
    (let ((buf (generate-new-buffer (format "%s · %s" (file-name-nondirectory path) label))))
      (with-current-buffer buf
        (when rev
          (let ((default-directory (file-name-as-directory root)))
            (process-file "git" nil '(t nil) nil "show" (format "%s:%s" rev path))))
        (let ((buffer-file-name (expand-file-name path root)))
          (ignore-errors (set-auto-mode)))
        (goto-char (point-min))
        (set-buffer-modified-p nil)
        (setq buffer-read-only t))
      buf))

  (defun my/git-view-side-by-side (&optional file)
    "FILE (the one at the cursor) before | after, side by side in Ediff.
q in Ediff's control panel comes back here."
    (interactive)
    (let* ((file (or file (my/git-view-file-at-point)))
           (info my/git-view-info)
           (root default-directory)
           (base (or (plist-get info :base) "HEAD"))
           (new (or (plist-get info :new) "worktree"))
           (status (plist-get file :status))
           (before (my/git-view-rev-buffer root (unless (equal status "A") base)
                                           (plist-get file :old)
                                           (format "before (%s)" (my/git-view-rev-label root base))))
           (after (cond ((equal status "D")
                         (my/git-view-rev-buffer root nil (plist-get file :new) "after: deleted"))
                        ((equal new "worktree")
                         (find-file-noselect (expand-file-name (plist-get file :new) root)))
                        ((equal new "index")
                         (my/git-view-rev-buffer root "" (plist-get file :new) "after (staged)"))
                        (t (my/git-view-rev-buffer root new (plist-get file :new)
                                                   (format "after (%s)" (my/git-view-rev-label root new))))))
           (temp (seq-filter (lambda (b) (not (buffer-file-name b))) (list before after))))
      (when (equal status "B") (user-error "A binary file: nothing to show side by side"))
      (require 'ediff)
      (let ((ediff-split-window-function #'split-window-horizontally)
            (ediff-window-setup-function #'ediff-setup-windows-plain))
        (ediff-buffers before after
                       (list (lambda ()
                               (add-hook 'ediff-quit-hook
                                         (lambda () (mapc #'kill-buffer (seq-filter #'buffer-live-p temp)))
                                         t t)))))))

  ;; ---- Startup layout -----------------------------------------------------
  ;; When Emacs starts without files, and in each new emacsclient window
  ;; without files, the frame is maximized and split in four:
  ;;   +------+------------------+------------------+
  ;;   | file | editor           | Claude           |
  ;;   | expl-|                  +------------------+
  ;;   | orer |                  | terminal (SPC ') |
  ;;   +------+------------------+------------------+
  ;; The explorer is treemacs's own side window: a thin column down the left
  ;; that stays put when the other windows change (SPC w + leaves it alone).
  ;; The cursor starts in the explorer: RET opens a file in the editor, a
  ;; shows Claude for the project under the cursor (started if needed).
  ;;
  ;; After a quit with SPC q q it opens in ~ instead (see "SPC q q starts
  ;; fresh" below); after SPC q r it opens in the project as usual.
  ;;
  ;; Which project they all open in is picked at startup:
  ;;   1. The newest file in recent files (SPC f r). It wins by default.
  ;;   2. The folder ansi-term was in when Emacs closed. It wins only if it is
  ;;      in another git repo, and that repo changed (a commit, or a file
  ;;      edited or added) after the recent file was last saved.
  ;; Claude only hears about files inside its own folder, so it starts at the
  ;; root of that project with the file open in the editor.

  ;; The shell reports each new folder to ansi-term (see .zshrc); save it.
  (defvar my/term-dir-file
    (expand-file-name "last-term-dir.eld" spacemacs-cache-directory)
    "The folder ansi-term was last in, read at the next start.")
  (defun my/term-remember-dir (&rest _)
    "Save the terminal's folder when the shell reports a new one."
    (when (and (derived-mode-p 'term-mode)
               (not (file-remote-p default-directory)))
      (let ((dir (expand-file-name default-directory)))
        (unless (equal dir (get 'my/term-remember-dir 'saved))
          (put 'my/term-remember-dir 'saved dir)
          (ignore-errors
            (with-temp-file my/term-dir-file (prin1 dir (current-buffer))))))))
  (advice-add 'term-handle-ansi-terminal-messages :after #'my/term-remember-dir)

  (defun my/saved-term-dir ()
    "The folder ansi-term was in when Emacs closed, if it still exists."
    (let ((dir (ignore-errors
                 (with-temp-buffer
                   (insert-file-contents my/term-dir-file)
                   (read (current-buffer))))))
      (and (stringp dir) (not (file-remote-p dir)) (file-directory-p dir) dir)))

  (defun my/real-recent-file (files)
    "First of FILES that still exists and isn't one of Emacs's own files."
    (cl-find-if (lambda (f)
                  (and (not (file-remote-p f))
                       (file-regular-p f)
                       (not (file-in-directory-p f user-emacs-directory))))
                files))

  (defun my/project-root (path)
    "Root of PATH's project, the folder Claude would use; else PATH's folder."
    (let ((dir (file-name-as-directory
                (expand-file-name (if (file-directory-p path)
                                      path
                                    (file-name-directory path))))))
      (if-let ((project (project-current nil dir)))
          (expand-file-name (project-root project))
        dir)))

  (defun my/git-root (dir)
    "Top folder of the git repo DIR is in; nil if none, or if it's the home folder."
    (let ((root (locate-dominating-file dir ".git")))
      (and root
           (not (file-equal-p root "~"))
           (file-name-as-directory (expand-file-name root)))))

  (defun my/repo-changed-after-p (root time)
    "Non-nil if git repo ROOT changed after TIME: a commit, or a file
edited or added (staged or not; files git ignores don't count)."
    (let ((default-directory root))
      (or (time-less-p
           time (string-to-number
                 (or (car (process-lines-ignore-status
                           "git" "log" "-1" "--format=%ct"))
                     "0")))
          (cl-some
           (lambda (line)
             ;; "XY path", or "XY old -> new" for a rename.
             (when (> (length line) 3)
               (let* ((path (substring line 3))
                      (path (car (last (split-string path " -> "))))
                      (attrs (file-attributes path)))
                 (and attrs
                      (time-less-p time (file-attribute-modification-time attrs))))))
           (process-lines-ignore-status
            "git" "status" "--porcelain" "--untracked-files=all")))))

  (defun my/startup-pick (recent-files term-dir)
    "Where the startup layout opens, from RECENT-FILES (newest first) and the
folder TERM-DIR ansi-term was last in. A plist:
  :root     Claude's and the explorer's folder
  :file     the file for the editor, or nil (then the editor shows :root)
  :term-dir the terminal's folder
  :why      a few words on why"
    (let* ((file (my/real-recent-file recent-files))
           (file-root (and file (my/project-root file)))
           (term-root (and term-dir (my/git-root term-dir)))
           (term-wins
            (and term-root
                 (or (not file)
                     (and (not (file-equal-p file-root term-root))
                          (my/repo-changed-after-p
                           term-root (file-attribute-modification-time
                                      (file-attributes file)))))))
           (root (cond (term-wins term-root)
                       (file-root)
                       (term-dir (file-name-as-directory (expand-file-name term-dir)))
                       (t (expand-file-name "~/")))))
      (list :root root
            :file (if term-wins
                      (my/real-recent-file
                       (cl-remove-if-not (lambda (f) (file-in-directory-p f root))
                                         recent-files))
                    file)
            :term-dir (if (and term-dir (file-in-directory-p term-dir root))
                          (file-name-as-directory (expand-file-name term-dir))
                        root)
            :why (cond ((and term-wins file)
                        (format "the terminal's repo changed after %s was saved"
                                (file-name-nondirectory file)))
                       (term-wins "the terminal's folder (no recent files)")
                       (file (format "newest recent file, %s"
                                     (file-name-nondirectory file)))
                       (term-dir "the terminal's folder")
                       (t "nothing to go on")))))

  (defun my/startup-pick-now ()
    "`my/startup-pick' for this machine: recent files and the saved terminal folder."
    (require 'recentf)
    (unless recentf-list (recentf-load-list))
    (my/startup-pick recentf-list (my/saved-term-dir)))

  (defun my/show-in (window wanted)
    "A `display-buffer' action that puts the buffer in WINDOW, which stays
dedicated if it was. Only for buffers WANTED (a predicate) says yes to:
others are displayed as usual. Without that, anything displayed while this
action is bound lands in WINDOW too: Spacemacs redrawing its home screen
while treemacs scanned the folder put the home screen over the explorer."
    (list (lambda (buffer _alist)
            (when (funcall wanted buffer)
              (let ((dedicated (window-dedicated-p window)))
                (set-window-buffer window buffer)
                (set-window-dedicated-p window dedicated))
              window))))

  (defun my/claude-buffer-p (buffer)
    "Non-nil if BUFFER is a Claude terminal (named *claude-code[...]*)."
    (string-prefix-p "*claude-code[" (buffer-name buffer)))

  (defun my/claude-window ()
    "The layout's Claude window, if it is still there."
    (cl-find-if (lambda (w) (eq (window-parameter w 'my/role) 'claude))
                (window-list nil 'nomini)))

  (defun my/claude-session-in (root)
    "A running Claude whose folder is ROOT, or nil."
    (cl-find-if (lambda (s)
                  (and (buffer-live-p (claude-code-ide-mcp-session-buffer s))
                       (file-equal-p (claude-code-ide-mcp-session-project-dir s) root)))
                (claude-code-ide-mcp--active-sessions)))

  (defun my/claude-call-showing (where fn)
    "Call FN, with any Claude window it opens going to WHERE: a window,
`side' for Claude's usual side window, or nil for out of sight."
    (let ((claude-code-ide-use-side-window
           (and (eq where 'side) claude-code-ide-use-side-window))
          (claude-code-ide-focus-on-open
           (and (eq where 'side) claude-code-ide-focus-on-open))
          (display-buffer-overriding-action
           (cond ((windowp where) (my/show-in where #'my/claude-buffer-p))
                 ((null where)
                  (list (lambda (buffer alist)
                          (and (my/claude-buffer-p buffer)
                               (display-buffer-no-window buffer alist)))
                        '(allow-no-window . t)))
                 (t display-buffer-overriding-action))))
      (funcall fn)))

  (defun my/claude-start (dir &optional resume-id where)
    "Start Claude in DIR, going back to conversation RESUME-ID if given.
WHERE is as in `my/claude-call-showing'."
    (require 'claude-code-ide)
    (let ((default-directory (file-name-as-directory dir))
          (claude-code-ide-cli-extra-flags
           (if resume-id
               (string-trim (concat claude-code-ide-cli-extra-flags
                                    " --resume " (shell-quote-argument resume-id)))
             claude-code-ide-cli-extra-flags)))
      ;; A second Claude in the same folder would ask for a name: auto-number.
      (cl-letf (((symbol-function 'claude-code-ide--read-instance-name)
                 (lambda (dir &rest _) (claude-code-ide--auto-instance-name dir))))
        (condition-case err
            (my/claude-call-showing where #'claude-code-ide--start-session)
          (error (message "Couldn't start Claude in %s: %s"
                          dir (error-message-string err)))))))

  (defun my/claude-boot (window root)
    "Show Claude for ROOT in WINDOW. Right after SPC q r, bring back the saved
conversations instead: the one in ROOT (else the first) in WINDOW, the
others running out of sight (SPC a c t shows them)."
    (let* ((saved (my/claude-read-restart-file))
           (main (or (cl-find-if (lambda (s) (file-equal-p (car s) root)) saved)
                     (car saved))))
      (dolist (s saved)
        (unless (eq s main) (my/claude-start (car s) (cadr s) nil)))
      (cond (main (my/claude-start (car main) (cadr main) window))
            ;; A second window on the same project shares its Claude.
            ((my/claude-show-running window root))
            (t (my/claude-start root nil window)))))

  (defun my/claude-show-running (window root)
    "Show the Claude already running in ROOT in WINDOW. Nil if there is none."
    (require 'claude-code-ide)
    (when-let ((session (my/claude-session-in root)))
      (set-window-buffer window (claude-code-ide-mcp-session-buffer session))
      t))

  ;; Claude hears about the buffer you're in, and only once you move in it.
  ;; With the cursor in the explorer it would hear about nothing, so when a
  ;; Claude connects, and you aren't in one of its files, tell it about the
  ;; file showing in the editor (or the last window used with one of its files).
  (defun my/claude-editor-window (root)
    "The window whose file Claude in ROOT should hear about, or nil."
    (cl-find-if (lambda (w)
                  (let ((f (buffer-file-name (window-buffer w))))
                    (and f (file-in-directory-p f root))))
                (sort (window-list nil 'nomini)
                      (lambda (a b)
                        (or (eq (window-parameter a 'my/role) 'editor)
                            (and (not (eq (window-parameter b 'my/role) 'editor))
                                 (> (window-use-time a) (window-use-time b))))))))

  (defun my/claude-share-editor-file (session)
    "Tell Claude SESSION about the editor's file, unless you're in one of its files."
    (when (claude-code-ide-mcp-session-client session)
      (let* ((root (claude-code-ide-mcp-session-project-dir session))
             (here (buffer-file-name (window-buffer (selected-window))))
             (win (my/claude-editor-window root)))
        (when (and win (not (and here (file-in-directory-p here root))))
          (with-selected-window win
            (claude-code-ide-mcp-server-update-last-active-buffer
             (claude-code-ide-mcp-session-session-id session) (current-buffer))
            (claude-code-ide-mcp--send-selection-for-project root))))))

  (defun my/claude-on-connect (session &rest _)
    ;; A moment later: right at connect, Claude isn't listening yet.
    (run-with-timer 1 nil #'my/claude-share-editor-file session))
  (advice-add 'claude-code-ide-mcp--on-open :after #'my/claude-on-connect)

  ;; In the explorer: a shows Claude for the folder under the cursor. Claude
  ;; can't move, so it is the Claude already running there, or a new one;
  ;; the one it replaces keeps running (SPC a c t). The folder used is the
  ;; project's root, since Claude only hears about files inside its folder.
  (defun my/claude-here ()
    "Show Claude for the project of the file or folder under the cursor."
    (interactive)
    (require 'claude-code-ide)
    (let* ((btn (treemacs-current-button))
           (path (and btn (treemacs-button-get btn :path))))
      (unless (stringp path) (user-error "Put the cursor on a file or folder"))
      (let* ((root (my/project-root path))
             (where (or (my/claude-window) 'side))
             (session (my/claude-session-in root)))
        (if (not session)
            (my/claude-start root nil where)
          (my/claude-call-showing
           where (lambda ()
                   (claude-code-ide--display-buffer-in-side-window
                    (claude-code-ide-mcp-session-buffer session))))
          (my/claude-share-editor-file session))
        (message "Claude: %s" (abbreviate-file-name root)))))
  (with-eval-after-load 'treemacs
    (define-key treemacs-mode-map (kbd "a") #'my/claude-here))
  (with-eval-after-load 'treemacs-evil
    (define-key evil-treemacs-state-map (kbd "a") #'my/claude-here))

  (defun my/ide-layout (pick)
    "Show the explorer down the left and split the rest of the frame into
the editor, then Claude over the terminal on the right, in PICK's
project (see `my/startup-pick').
Leaves the cursor in the explorer."
    (let* ((root (plist-get pick :root))
           (editor-win (selected-window))
           (claude-win (split-window editor-win nil 'right))
           (term-win (split-window claude-win nil 'below)))
      (set-window-parameter claude-win 'my/role 'claude)
      (set-window-parameter editor-win 'my/role 'editor)
      ;; The editor first: its file is what Claude hears about on connecting.
      (with-selected-window editor-win
        (cond ((plist-get pick :file) (find-file (plist-get pick :file)))
              ((plist-get pick :home)
               (switch-to-buffer spacemacs-buffer-name)
               (setq default-directory root))
              (t (dired root))))
      (with-selected-window term-win
        (let ((default-directory (plist-get pick :term-dir)))
          (my/term-here)))
      ;; Treemacs opens its own side window (`treemacs-width' wide), which
      ;; other buffers never land in.
      (with-selected-window editor-win
        (let ((default-directory root))
          (condition-case err
              (treemacs-add-and-display-current-project-exclusively)
            (error (message "The explorer didn't open: %s"
                            (error-message-string err))))))
      ;; Other buffers (help, magit, ...) open in the editor, not over these.
      (dolist (w (list claude-win term-win))
        (set-window-dedicated-p w 'my/ide))
      (my/claude-boot claude-win root)
      (select-window (or (and (fboundp 'treemacs-get-local-window)
                              (treemacs-get-local-window))
                         editor-win))
      (message "Opened in %s: %s"
               (abbreviate-file-name root) (plist-get pick :why))))

  ;; ---- SPC q q starts fresh next time --------------------------------------
  ;; Quitting with SPC q q (also SPC q Q and SPC q s) leaves a note, and the
  ;; next start opens the layout in ~ instead of a project: Claude, terminal
  ;; and explorer in ~, the home screen in the editor. SPC q r, or closing
  ;; the window, leaves no note, so the layout opens in the project.
  ;; The note is written only if Emacs really exits (not if the quit is
  ;; cancelled), and read once at the next start.
  (defvar my/fresh-start-file
    (expand-file-name "fresh-start" spacemacs-cache-directory)
    "Exists after a quit with SPC q q: the next start is a fresh one.")
  (defvar my/quitting-fresh nil
    "Non-nil while SPC q q is quitting.")
  (defun my/quit-fresh (fn &rest args)
    "Around SPC q q: if Emacs really exits, the next start is fresh."
    (let ((my/quitting-fresh t))
      (apply fn args)))
  (advice-add 'spacemacs/prompt-kill-emacs :around #'my/quit-fresh)
  (advice-add 'spacemacs/kill-emacs :around #'my/quit-fresh)
  (defun my/note-fresh-start ()
    "On exit, leave the fresh-start note if SPC q q is quitting."
    (when my/quitting-fresh
      (ignore-errors (with-temp-file my/fresh-start-file))))
  (add-hook 'kill-emacs-hook #'my/note-fresh-start)
  (defun my/fresh-pick ()
    "Where the layout opens after SPC q q: ~, with the home screen in the editor."
    (let ((home (expand-file-name "~/")))
      (list :root home :file nil :home t :term-dir home
            :why "fresh start (last quit was SPC q q; SPC q r keeps the project)")))
  (defun my/take-fresh-start-note ()
    "Non-nil if the last quit was SPC q q. Deletes the note either way."
    (when (file-exists-p my/fresh-start-file)
      (ignore-errors (delete-file my/fresh-start-file))
      t))

  ;; ---- SPC w + ------------------------------------------------------------
  ;; Spacemacs's SPC w + needs exactly two windows and fails whenever the
  ;; explorer is open: treemacs is a side window, and the toggle tries to
  ;; make it the only window. This one counts only the other windows: with
  ;; two of them it flips them between side by side and stacked, and leaves
  ;; the explorer (and any other side window) where it is.
  (setq treemacs-width 25)              ; the explorer column, in characters

  (defun my/window-layout-toggle ()
    "Flip the two windows between side by side and stacked.
Side windows, such as the explorer, don't count and stay where they are."
    (interactive)
    (let* ((main (window-main-window))
           (first (window-child main))
           (second (and first (window-next-sibling first))))
      (unless (and (window-live-p first) (window-live-p second)
                   (null (window-next-sibling second)))
        (user-error "SPC w + needs exactly two windows (the explorer doesn't count)"))
      (let ((stacked (window-combined-p first))
            (state (window-state-get second))
            (selected (eq (selected-window) second)))
        (delete-window second)
        (let ((new (split-window first nil (if stacked 'right 'below))))
          (window-state-put state new)
          (when selected (select-window new))))))
  (spacemacs/set-leader-keys "w+" #'my/window-layout-toggle)

  ;; ---- ide-mode (SPC a i) -------------------------------------------------
  ;; A window of its own for one project, like VS Code: the explorer on the
  ;; left, the editor, a terminal underneath, and an AI pane on the right that
  ;; you show and hide like Copilot Chat. The pane starts as Claude; SPC a i s
  ;; switches it to another AI:
  ;;   claude          Claude Code, which sees the project through Emacs
  ;;   copilot         GitHub Copilot CLI, running in the project's folder
  ;;   personalserver  your own OpenAI-compatible server, in a gptel chat; set
  ;;                   up with the same git config as quirky/ai_backends.py
  ;; A hidden AI keeps running, so showing it again brings the chat back.
  ;; The startup window is left as it is: the IDE window has a Spacemacs
  ;; layout of its own (SPC l), named after the project.
  ;;   SPC a i i  open this project's IDE window (or go back to it)
  ;;   SPC a i a  show / hide the AI pane; also C-M-b (Ctrl+Alt+B, as in
  ;;              VS Code), which works while typing in Claude too
  ;;   SPC a i s  switch this window's AI
  (defconst my/ide-ai-servers '("claude" "copilot" "personalserver"))
  (defvar persp-init-new-frame-behaviour-override) ; persp-mode's, bound below
  (defvar my/ide-ai-last "claude"
    "The AI picked last: the default next time. Kept across restarts.")
  (with-eval-after-load 'savehist
    (add-to-list 'savehist-additional-variables 'my/ide-ai-last))

  (defun my/ide-name (root)
    "ROOT's folder name, used in window and buffer names."
    (file-name-nondirectory (directory-file-name root)))

  (defun my/ide-root ()
    "This IDE window's project; in any other window, the current buffer's."
    (or (frame-parameter nil 'my/ide)
        (my/project-root (or (buffer-file-name) default-directory))))

  (defun my/ide-frame (root)
    "The open IDE window for ROOT, or nil."
    (cl-find-if (lambda (frame)
                  (let ((r (frame-parameter frame 'my/ide)))
                    (and r (file-equal-p r root))))
                (frame-list)))

  (defun my/ide-open ()
    "Open the IDE window for the current buffer's project, or go back to it."
    (interactive)
    (let* ((file (buffer-file-name))
           (root (my/project-root (or file default-directory)))
           (frame (my/ide-frame root)))
      (unless frame
        ;; `my/laid-out': never given the startup layout (`my/layout-frame-p').
        ;; A Spacemacs layout (perspective) of its own: in the shared one, the
        ;; new window would come up as a copy of the window you're in.
        (my/ide-forget-layout (format "IDE: %s" (my/ide-name root)))
        (my/ide-lsp-folder root)
        (setq frame (let ((persp-init-new-frame-behaviour-override
                           (format "IDE: %s" (my/ide-name root))))
                      (make-frame `((name . ,(format "IDE: %s" (my/ide-name root)))
                                    (my/ide . ,root)
                                    (my/laid-out . t)
                                    (fullscreen . maximized)))))
        (with-selected-frame frame
          ;; Whatever the layout brought along goes: the IDE starts from one window.
          (let ((ignore-window-parameters t))
            (delete-other-windows))
          (my/ide-build root file)
          (my/ide-fresh-workspace frame))
        ;; The window maximizes a moment later and stretches the explorer.
        (run-with-timer 0.5 nil #'my/ide-explorer-width frame))
      (select-frame-set-input-focus frame)))

  (defun my/ide-explorer-width (frame)
    "Put FRAME's explorer back to `treemacs-width' columns."
    (when (frame-live-p frame)
      (with-selected-frame frame
        (when-let ((win (and (fboundp 'treemacs-get-local-window)
                             (treemacs-get-local-window))))
          (with-selected-window win
            (treemacs--set-width treemacs-width))))))

  (defun my/ide-lsp-folder (root)
    "Tell the language servers (clangd...) that ROOT is a project, so its
first file doesn't stop the IDE with \"not part of any project\"."
    (when (require 'lsp-mode nil t)
      (let ((dir (directory-file-name (expand-file-name root)))
            (session (lsp-session)))
        (unless (or (member dir (lsp-session-folders session))
                    (member dir (lsp-session-folders-blocklist session)))
          (lsp-workspace-folders-add dir)))))

  (defun my/ide-forget-layout (name)
    "Forget the windows Spacemacs layout NAME remembers from a closed IDE
window, or they would come back over the new one."
    (when (fboundp 'persp-get-by-name)
      (let ((persp (persp-get-by-name name)))
        (when (and persp (not (eq persp :nil)) (persp-p persp))
          (setf (cl-struct-slot-value 'perspective 'window-conf persp) nil)
          (dolist (key '(gui-eyebrowse-window-configs gui-eyebrowse-current-slot
                                                      gui-eyebrowse-last-slot term-eyebrowse-window-configs
                                                      term-eyebrowse-current-slot term-eyebrowse-last-slot))
            (set-persp-parameter key nil persp))))))

  (defun my/ide-fresh-workspace (frame)
    "Make FRAME's workspace (SPC l w) remember the IDE as just built, not
the window FRAME was opened from."
    (when (fboundp 'eyebrowse-init)
      (eyebrowse--set 'window-configs nil frame)
      (eyebrowse-init frame)
      (when (fboundp 'spacemacs/save-eyebrowse-for-perspective)
        (spacemacs/save-eyebrowse-for-perspective frame))))

  (defun my/ide-build (root file)
    "Lay out this new window for ROOT: the editor showing FILE (else ROOT's
folder), ROOT's own terminal underneath, the explorer on the left. The AI
pane starts hidden, so opening the window asks nothing."
    (let* ((editor-win (selected-window))
           (term-win (split-window editor-win
                                   (- (max 8 (round (* 0.3 (window-total-height editor-win)))))
                                   'below)))
      (set-window-parameter editor-win 'my/role 'editor)
      (set-window-parameter term-win 'my/role 'terminal)
      (with-selected-window editor-win
        (if file (find-file file) (dired root)))
      (with-selected-window term-win
        (my/ide-terminal root))
      ;; Help, magit and the like open in the editor, not over the terminal.
      (set-window-dedicated-p term-win 'my/ide)
      (with-selected-window editor-win
        (let ((default-directory root))
          (condition-case err
              (treemacs-add-and-display-current-project-exclusively)
            (error (message "The explorer didn't open: %s"
                            (error-message-string err))))))
      (my/ide-tab-show 'ai)             ; the AI pane starts hidden
      (select-window editor-win)
      (message "IDE: %s   (SPC a i a: AI pane)" (abbreviate-file-name root))))

  (defun my/ide-terminal (root)
    "Show ROOT's own terminal in the selected window, starting it if needed."
    (let* ((name (format "ide-term[%s]" (my/ide-name root)))
           (buf (get-buffer (format "*%s*" name))))
      (if (and buf (get-buffer-process buf))
          (switch-to-buffer buf)
        (when buf (kill-buffer buf))
        (let ((default-directory (file-name-as-directory root)))
          (ansi-term (or (bound-and-true-p shell-pop-term-shell) shell-file-name)
                     name)))))

  (defun my/ide-ai-window ()
    "The AI pane in this window, if it's showing: the IDE's, or Claude's
window in the startup layout."
    (cl-find-if (lambda (w) (memq (window-parameter w 'my/role) '(ide-ai claude)))
                (window-list nil 'nomini)))

  (defun my/ide-ai-ask ()
    "Ask which AI to use; it is the default next time."
    (setq my/ide-ai-last
          (completing-read (format "Which AI? (claude, copilot, personalserver) [%s]: "
                                   my/ide-ai-last)
                           my/ide-ai-servers nil t nil nil my/ide-ai-last)))

  (defun my/ide-ai-toggle ()
    "Show or hide the AI pane: Claude, unless SPC a i s picked another AI."
    (interactive)
    (if-let ((win (my/ide-ai-window)))
        (my/ide-pane-hide win)          ; the AI keeps running, out of sight
      (my/ide-ai-show (or (frame-parameter nil 'my/ide-ai) "claude"))))

  (defun my/ide-ai-width (wide)
    "The AI pane's width in columns: 38% of the window, 60% if WIDE."
    (round (* (if wide 0.6 0.38) (window-total-width (frame-root-window)))))

  (defun my/ide-ai-side-window ()
    "A new, empty AI pane down the whole right side of the window, as a side
window: a 3-way merge (Ediff) rearranges the other windows, not this one."
    (display-buffer-in-side-window
     (get-buffer-create " *AI pane*")
     `((side . right) (slot . 0)
       (window-width . ,(my/ide-ai-width nil))
       (window-parameters . ((no-delete-other-windows . t))))))

  (defun my/ide-ai-wider ()
    "Make the AI pane wide (60% of the window), or back to its usual 38%.
Opens it first if it's hidden."
    (interactive)
    (let ((win (or (my/ide-ai-window)
                   (progn (my/ide-ai-toggle) (my/ide-ai-window)))))
      (when win
        (let* ((narrow (my/ide-ai-width nil))
               (wide (my/ide-ai-width t))
               (now (window-total-width win))
               (want (if (< now (/ (+ narrow wide) 2)) wide narrow)))
          (condition-case nil
              (window-resize win (- want now) t)
            (error (message "No room to make %s %s" (my/ide-ai-name)
                            (if (= want wide) "wider" "narrower"))))))))

  (defun my/ide-pane-hide (win)
    "Close the pane WIN. From inside it, land in the editor (in a merge, on
its control panel, where its keys work), not a random window. The AI pane
and the explorer leave a tab on their edge (`my/ide-tab-show')."
    (let ((pane (cond ((memq (window-parameter win 'my/role) '(ide-ai claude)) 'ai)
                      ((eq win (my/ide-explorer-window)) 'explorer))))
      (when (eq win (selected-window))
        (select-window (or (my/merge-control-window)
                           (my/ide-role-window 'editor)
                           (get-mru-window nil nil t)
                           (window-main-window))))
      (delete-window win)
      (when pane (my/ide-tab-show pane))))

  (defun my/ide-role-window (role)
    "The window in this frame with `my/role' ROLE (editor, terminal...), or nil."
    (cl-find-if (lambda (w) (eq (window-parameter w 'my/role) role))
                (window-list nil 'nomini)))

  (defun my/ide-ai-switch ()
    "Ask which AI this window uses, and show it. The old one keeps running."
    (interactive)
    (my/ide-ai-show (my/ide-ai-ask)))

  (defun my/ide-ai-show (server)
    "Show SERVER for this window's project in the AI pane, opening the pane."
    (let* ((root (my/ide-root))
           (_ (my/ide-ai-check server root)) ; a hint, before any pane opens
           (win (my/ide-ai-window))
           (new (not win))
           (had-tab nil))
      (when new
        (when (my/ide-tab-window 'ai)
          (setq had-tab t)
          (my/ide-tab-hide 'ai))        ; the pane goes where its tab was
        (setq win (if (my/merge-control-window)
                      (my/ide-ai-side-window)
                    (let ((main (window-main-window)))
                      (split-window main (- (my/ide-ai-width nil)) 'right))))
        (set-window-parameter win 'my/role 'ide-ai))
      (condition-case err
          (progn
            (set-window-dedicated-p win nil)
            (pcase server
              ("claude" (unless (my/claude-show-running win root)
                          (my/claude-start root nil win)))
              ("copilot" (set-window-buffer win (my/ide-copilot-buffer root)))
              ("personalserver" (set-window-buffer win (my/ide-server-buffer root))))
            (set-window-dedicated-p win 'my/ide)
            (set-frame-parameter nil 'my/ide-ai server)
            (select-window win))
        (error (when (and new (window-live-p win))
                 (delete-window win)
                 (when had-tab (my/ide-tab-show 'ai)))
               (signal (car err) (cdr err))))))

  (defun my/ide-ai-check (server root)
    "Stop with a hint if SERVER can't run yet."
    (pcase server
      ("copilot"
       (unless (executable-find "copilot")
         (user-error "Copilot CLI isn't installed: npm install -g @github/copilot, then copilot login")))
      ("personalserver" (my/ide-server-settings root))))

  (defun my/ide-copilot-buffer (root)
    "The Copilot CLI running in ROOT, started if needed."
    (require 'eat)
    (let* ((name (format "copilot[%s]" (my/ide-name root)))
           (buf (get-buffer (format "*%s*" name))))
      (if (and buf (get-buffer-process buf))
          buf
        (let ((default-directory (file-name-as-directory root)))
          (eat-make name "copilot")))))

  (defun my/ide-git-config (root key)
    "git config KEY as seen from ROOT (its repo's, else your global), or nil."
    (let ((default-directory (file-name-as-directory root)))
      (with-temp-buffer
        (and (eql 0 (process-file "git" nil t nil "config" "--get" key))
             (let ((value (string-trim (buffer-string))))
               (and (not (string-empty-p value)) value))))))

  (defun my/ide-server-from-url (url)
    "Split URL, such as http://host:11434/v1, into (PROTOCOL HOST ENDPOINT),
as gptel wants it. Like ai_backends.py, the chat goes to URL/chat/completions."
    (let ((trimmed (and url (replace-regexp-in-string "/+\\'" "" url))))
      (unless (and trimmed
                   (string-match "\\`\\(https?\\)://\\([^/]+\\)\\(/.*\\)?\\'" trimmed))
        (user-error "quirky-ai.serverUrl should look like http://HOST:PORT/v1, not %S" url))
      (list (match-string 1 trimmed) (match-string 2 trimmed)
            (concat (or (match-string 3 trimmed) "") "/chat/completions"))))

  (defun my/ide-server-settings (root)
    "(PROTOCOL HOST ENDPOINT MODEL) for your own AI server, or a hint to set it up."
    (let ((url (my/ide-git-config root "quirky-ai.serverUrl"))
          (model (my/ide-git-config root "quirky-ai.serverModel")))
      (unless (and url model)
        (user-error "Set up your server first: git config --global quirky-ai.serverUrl http://HOST:PORT/v1; git config --global quirky-ai.serverModel MODEL"))
      (append (my/ide-server-from-url url) (list model))))

  (defun my/ide-server-buffer (root)
    "A gptel chat with your own AI server, for ROOT. C-c RET sends.
Nothing from the project is added to it unless you add it."
    (require 'gptel)
    (pcase-let* ((`(,protocol ,host ,endpoint ,model) (my/ide-server-settings root))
                 (backend (gptel-make-openai "Personal server"
                            :protocol protocol :host host :endpoint endpoint
                            :stream t :models (list (intern model))
                            :header (lambda (_info)
                                      (when-let ((key (getenv "QUIRKY_AI_SERVER_KEY")))
                                        `(("Authorization" . ,(concat "Bearer " key)))))))
                 (buf (gptel (format "*AI[%s]*" (my/ide-name root)))))
      (with-current-buffer buf
        (setq default-directory (file-name-as-directory root))
        (setq-local gptel-backend backend
                    gptel-model (intern model)))
      buf))

  (spacemacs/declare-prefix "ai" "ide")
  (spacemacs/set-leader-keys
    "aii" #'my/ide-open
    "aia" #'my/ide-ai-toggle
    "ais" #'my/ide-ai-switch)

  ;; Ctrl+Alt+B shows / hides the AI pane, as in VS Code. It works everywhere,
  ;; typing in Claude's or the IDE's terminal included (where SPC is a space).
  (global-set-key (kbd "C-M-b") #'my/ide-ai-toggle)
  (with-eval-after-load 'eat
    (evil-define-key 'insert eat-mode-map (kbd "C-M-b") #'my/ide-ai-toggle))
  (with-eval-after-load 'term
    (evil-define-key 'insert term-raw-map (kbd "C-M-b") #'my/ide-ai-toggle))

  ;; ---- ide-mode: the mouse on the panes (both layouts) ------------------------
  ;; As in VS Code:
  ;;   - One click on a file in the explorer opens it in the editor; one click
  ;;     on a folder opens or closes it.
  ;;   - Drag the edge of the AI pane (Claude) or of the explorer until the
  ;;     pane is nearly shut, let go, and it snaps shut. Claude keeps running.
  ;;   - A hidden pane leaves a thin tab on its edge (› Files on the left,
  ;;     ‹ Claude on the right): click it, or drag its edge back out, and the
  ;;     pane comes back.
  ;;   - Right-click shows / hides either pane: in any window, on any mode line
  ;;     (the bar under a window) or on the line between two windows. Hidden
  ;;     panes come back the same way, or with C-M-b (AI) / SPC a i e (explorer).
  ;;   - SPC a i l (L in a merge's control panel, or right-click) puts the
  ;;     panes back as they started: see `my/ide-reset-layout'.
  (defconst my/ide-snap-columns 16
    "A pane dragged narrower than this many columns snaps shut. Emacs stops
a drag at `window-min-width' (10), so this has to be above that.")

  (defun my/ide-explorer-window ()
    "The explorer (treemacs) in this window, if it's showing."
    (and (fboundp 'treemacs-get-local-window) (treemacs-get-local-window)))

  (defun my/ide-explorer-toggle ()
    "Show or hide the file explorer on the left."
    (interactive)
    (if-let ((win (my/ide-explorer-window)))
        (my/ide-pane-hide win)
      (require 'treemacs)
      (my/ide-tab-hide 'explorer)
      ;; Spacemacs puts the explorer back at the width it last saw: not the
      ;; sliver it was dragged down to before it snapped shut.
      (set-frame-parameter nil 'spacemacs-treemacs-preserved-width treemacs-width)
      (if (eq (treemacs-current-visibility) 'exists)
          (treemacs-select-window)
        (let ((default-directory (my/ide-root)))
          (treemacs-add-and-display-current-project-exclusively)))
      (my/ide-explorer-width (selected-frame))))

  (defun my/ide-open-file (file)
    "Open FILE in the editor pane (else the last window used for files)."
    (let ((win (or (my/ide-role-window 'editor)
                   (get-mru-window nil nil t)
                   (get-largest-window nil nil t))))
      (if (not win)
          (find-file-other-window file)
        (select-window win)
        (find-file file))))

  (defun my/explorer-click (event)
    "One click in the explorer: a file opens in the editor, a folder opens
or closes."
    (interactive "e")
    (let ((posn (event-start event)))
      (select-window (posn-window posn))
      (when (numberp (posn-point posn))
        (goto-char (posn-point posn)))
      (when-let ((btn (treemacs-current-button)))
        (let ((path (treemacs-button-get btn :path)))
          (if (and (stringp path) (file-regular-p path))
              (my/ide-open-file path)
            (treemacs-TAB-action))))))
  (with-eval-after-load 'treemacs
    (define-key treemacs-mode-map [mouse-1] #'my/explorer-click)
    ;; The second click of a double click would close the folder again.
    (define-key treemacs-mode-map [double-down-mouse-1] #'ignore)
    (define-key treemacs-mode-map [double-mouse-1] #'ignore))

  ;; Snapping: while an edge is dragged, `track-mouse' is `dragging'. Once it
  ;; isn't (the button is up), a pane left narrower than the limit closes.
  (defvar my/ide-snap-timer nil)

  (defun my/ide-snap-watch (frame)
    "A window changed size: if an edge is being dragged, wait for the drop."
    (when (and (eq track-mouse 'dragging) (null my/ide-snap-timer))
      (setq my/ide-snap-timer
            (run-with-timer 0.1 0.1 #'my/ide-snap-check frame (float-time)))))
  (add-hook 'window-size-change-functions #'my/ide-snap-watch)

  (defun my/ide-snap-check (frame started)
    "The drag is over (or a minute went by): snap shut what's too narrow."
    (unless (and (eq track-mouse 'dragging) (< (- (float-time) started) 60))
      (cancel-timer my/ide-snap-timer)
      (setq my/ide-snap-timer nil)
      (when (frame-live-p frame)
        (with-selected-frame frame
          (my/ide-snap)
          (my/process-resize-after-drop)))))

  ;; Dragging an edge, smoothly and as far as you like:
  ;;   - Emacs ends a drag as soon as one mouse movement lands on something
  ;;     its drag doesn't expect: a fringe (the thin strip down the side of
  ;;     a window) or a scroll bar (Claude has one). When Emacs is busy the
  ;;     edge runs behind the pointer, so that happened every few columns:
  ;;     you could only drag a little at a time. They count as the drag now.
  ;;   - Each column of a drag resized every terminal showing (Claude, the
  ;;     IDE's), and Claude redrew its whole screen: half the time of each
  ;;     step. Terminals get their new size once, when you let go.
  (defun my/drag-line-keep-going (fn &rest args)
    "Around `mouse-drag-line': movements over fringes and scroll bars go on
with the drag instead of ending it."
    (let ((set-map (symbol-function 'set-transient-map)))
      (cl-letf (((symbol-function 'set-transient-map)
                 (lambda (map &rest rest)
                   (dolist (area '(left-fringe right-fringe vertical-scroll-bar
                                               horizontal-scroll-bar tab-line))
                     (define-key map (vector area) map))
                   (apply set-map map rest))))
        (apply fn args))))
  (advice-add 'mouse-drag-line :around #'my/drag-line-keep-going)

  (defvar my/process-resize-pending nil
    "Non-nil when a drag held back resizing the terminals.")

  (defun my/process-resize-after-drag (fn &rest args)
    "Around `window--adjust-process-windows': not while an edge is dragged."
    (if (eq track-mouse 'dragging)
        (setq my/process-resize-pending t)
      (setq my/process-resize-pending nil)
      (apply fn args)))
  (advice-add 'window--adjust-process-windows :around #'my/process-resize-after-drag)

  (defun my/process-resize-after-drop ()
    "The drag is over: give the terminals the size it held back."
    (when my/process-resize-pending
      (window--adjust-process-windows)))

  (defun my/ide-snap ()
    "Close the AI pane or the explorer if it is narrower than `my/ide-snap-columns';
open one whose tab was dragged out past `my/ide-tab-open-columns'."
    (let ((ai (my/ide-ai-window))
          (explorer (my/ide-explorer-window)))
      (when (and ai (< (window-total-width ai) my/ide-snap-columns))
        (my/ide-pane-hide ai)
        (message "AI pane hidden, still running: drag its tab back out, click it, or C-M-b"))
      (when (and explorer (window-live-p explorer)
                 (< (window-total-width explorer) my/ide-snap-columns))
        (my/ide-pane-hide explorer)
        (set-frame-parameter nil 'spacemacs-treemacs-preserved-width treemacs-width)
        (message "Explorer hidden: drag its tab back out, click it, or SPC a i e"))
      ;; A tab dragged out opens its pane, at its usual width.
      (dolist (pane '(explorer ai))
        (let ((tab (my/ide-tab-window pane)))
          (when (and tab (>= (window-total-width tab) my/ide-tab-open-columns))
            (my/ide-tab-open pane))))))

  ;; Tabs: a hidden pane leaves a strip a few columns wide on its edge of the
  ;; window, a side window like the explorer, so Ediff's merges keep it too.
  (defconst my/ide-tab-columns 3 "How wide a hidden pane's tab is.")
  (defconst my/ide-tab-open-columns 8
    "A tab dragged out to this many columns opens its pane.")

  (defface my/ide-tab '((t :background "#1d2027" :foreground "#8fa8c8" :weight bold :extend t))
    "A hidden pane's tab.")

  (defvar my/ide-tab-map
    (let ((map (make-sparse-keymap)))
      (define-key map [down-mouse-1] #'ignore)
      (define-key map [mouse-1] #'my/ide-tab-click)
      map)
    "Keys on a hidden pane's tab: a click opens the pane.")

  (defun my/ide-tab-buffer (pane)
    "The buffer of PANE's tab (`explorer' or `ai'): its name down the strip."
    (let ((buf (get-buffer-create (if (eq pane 'explorer) " *explorer tab*" " *AI tab*")))
          (label (if (eq pane 'explorer) "Files" (my/ide-ai-name))))
      (with-current-buffer buf
        (when (bound-and-true-p evil-local-mode) (evil-local-mode -1)) ; clicks are ours
        (let ((inhibit-read-only t))
          (erase-buffer)
          (insert (if (eq pane 'explorer) " ›\n\n" " ‹\n\n"))
          (dolist (c (string-to-list label)) (insert " " c "\n"))
          (insert (make-string 200 ?\n))  ; the whole strip is coloured, and clickable
          (add-text-properties (point-min) (point-max)
                               `(face my/ide-tab keymap ,my/ide-tab-map
                                      help-echo ,(format "Click, or drag this edge out: show %s"
                                                         (if (eq pane 'explorer) "the explorer" label))
                                      pointer hand)))
        (setq-local mode-line-format nil
                    header-line-format nil
                    cursor-type nil
                    truncate-lines t
                    buffer-read-only t)
        (goto-char (point-min))
        (use-local-map my/ide-tab-map))
      buf))

  (defun my/ide-tab-window (pane)
    "PANE's tab in this window, if it's showing."
    (cl-find-if (lambda (w) (eq (window-parameter w 'my/ide-tab) pane))
                (window-list nil 'nomini)))

  (defun my/ide-tab-show (pane)
    "Put PANE's tab on its edge: the explorer's on the left, the AI's on the right."
    (unless (my/ide-tab-window pane)
      (let* ((window-min-width 1)       ; narrower than any window may usually be
             (win
              (display-buffer-in-side-window
               (my/ide-tab-buffer pane)
               `((side . ,(if (eq pane 'explorer) 'left 'right)) (slot . 0)
                 (window-width . ,my/ide-tab-columns)
                 (dedicated . t)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t)
                                       (my/ide-tab . ,pane)))))))
        ;; No fringes or scroll bar: the strip's few columns are for its text.
        (when win
          (set-window-fringes win 0 0)
          (set-window-margins win 0 0)
          (set-window-scroll-bars win 0 nil 0 nil))
        win)))

  (defun my/ide-tab-hide (pane)
    "Take PANE's tab away (its pane is about to show)."
    (when-let ((win (my/ide-tab-window pane)))
      (delete-window win)))

  (defun my/ide-tab-open (pane)
    "Show PANE in place of its tab. In a merge the cursor stays in the
control panel for the explorer; Claude gets it, to type in."
    (my/ide-tab-hide pane)
    (pcase pane
      ('explorer (if (my/merge-control-window)
                     (my/merge-explorer-toggle)
                   (my/ide-explorer-toggle)))
      ('ai (my/ide-ai-show (or (frame-parameter nil 'my/ide-ai) "claude")))))

  (defun my/ide-tab-click (event)
    "A click on a tab: show its pane."
    (interactive "e")
    (let ((win (posn-window (event-start event))))
      (when (windowp win)
        (with-selected-frame (window-frame win)
          (my/ide-tab-open (window-parameter win 'my/ide-tab))))))

  ;; Putting the panes back (SPC a i l): each kind of window has its own layout.
  (defun my/ide-layout-kind ()
    "Which layout `my/ide-reset-layout' would put back here: `merge', `ide' or nil."
    (cond ((my/merge-control-window) 'merge)
          ((frame-parameter nil 'my/ide) 'ide)))

  (defun my/ide-reset-layout ()
    "Put this window's panes back as they started:
  in a 3-way merge  the explorer on the left, Claude down the right (38%),
                    yours | theirs over the result | the ancestor, and the
                    control panel at the bottom, with the cursor in it
  in the IDE        the explorer, the editor (on the same file), its terminal
                    underneath; the AI pane hidden, its tab on the right"
    (interactive)
    (pcase (my/ide-layout-kind)
      ('merge (my/merge-reset-layout))
      ('ide (my/ide-reset-ide-layout))
      (_ (user-error "Only the IDE (SPC a i i) and its 3-way merges have a layout to put back"))))

  (defun my/merge-reset-layout ()
    "`my/ide-reset-layout' in a 3-way merge."
    (let ((control (window-buffer (my/merge-control-window))))
      (dolist (pane '(explorer ai)) (my/ide-tab-hide pane))
      (when-let ((ai (my/ide-ai-window))) (delete-window ai)) ; back at its usual width below
      (select-window (my/merge-control-window))
      (with-current-buffer control
        (setq ediff-window-config-saved "") ; so Ediff lays its panes out again
        (ediff-recenter))
      (my/merge-show-panes)))

  (defun my/merge-show-panes ()
    "In a merge: the explorer and Claude showing, the cursor in the control panel."
    (unless (my/ide-explorer-window)
      (my/ide-tab-open 'explorer))
    (unless (my/ide-ai-window)
      (condition-case err
          (my/ide-tab-open 'ai)
        (error (message "%s didn't open: %s" (my/ide-ai-name) (error-message-string err)))))
    (when-let ((control (my/merge-control-window)))
      (select-window control)))

  (defun my/merge-start-layout ()
    "A merge in the IDE window starts with the explorer and Claude showing.
Runs in Ediff's control buffer when the merge starts."
    (when (and ediff-merge-job (frame-parameter nil 'my/ide))
      (my/merge-show-panes)))
  (add-hook 'ediff-startup-hook #'my/merge-start-layout 50)

  (defun my/ide-reset-ide-layout ()
    "`my/ide-reset-layout' in the IDE: built again as `my/ide-build' did."
    (let* ((root (frame-parameter nil 'my/ide))
           (editor (or (my/ide-role-window 'editor) (get-mru-window nil nil t)))
           (buf (and editor (window-buffer editor)))
           (file (and buf (buffer-file-name buf))))
      (select-window (or (cl-find-if (lambda (w) (not (window-parameter w 'window-side)))
                                     (window-list nil 'nomini))
                         (selected-window)))
      ;; Everything goes, side windows too; the AI and terminal keep running.
      (let ((ignore-window-parameters t))
        (delete-other-windows))
      (set-window-dedicated-p nil nil)
      (dolist (p '(my/role no-delete-other-windows))
        (set-window-parameter nil p nil))
      (if (frame-parameter nil 'my/ide-zen)
          (my/ide-zen-build root file)
        (my/ide-build root file))
      ;; A buffer that isn't a file (magit, help...) goes back in the editor too.
      (when (and buf (not file) (buffer-live-p buf) (not (my/claude-buffer-p buf)))
        (set-window-buffer (my/ide-role-window 'editor) buf))
      (my/ide-explorer-width (selected-frame))))

  ;; Zen (SPC a i z): for practice drills, the code on the left and the
  ;; program's output on the right, nothing else. The right pane is the IDE's
  ;; own terminal, where SPC a i r builds and runs, so a program can still
  ;; read what you type; no second shell. The explorer and the AI pane wait
  ;; as tabs on the edges (a click, or SPC a i e / SPC a i a, opens them).
  ;; SPC a i l keeps whichever layout is on; SPC a i z switches back.
  (defconst my/ide-zen-output-share 0.4
    "The share of the width the output pane gets in the zen layout.")

  (defun my/ide-zen-build (root file)
    "Lay out this IDE window for ROOT in zen: the editor on FILE (else ROOT's
folder) on the left, ROOT's terminal on the right, the explorer and the AI
pane as tabs."
    (let* ((editor-win (selected-window))
           (term-win
            ;; The editor and the output get a parent of their own that is
            ;; never merged away. Side by side, they'd otherwise join the
            ;; frame's row of windows once the AI pane opens and closes, and
            ;; its tab would come back between them instead of on the edge.
            (let ((window-combination-limit t))
              (split-window
               editor-win
               ;; Negative: the new window, on the right, gets this many columns.
               (- (max 30 (round (* my/ide-zen-output-share
                                    (window-total-width editor-win)))))
               'right))))
      (set-window-parameter editor-win 'my/role 'editor)
      (set-window-parameter term-win 'my/role 'terminal)
      (with-selected-window editor-win
        (if file (find-file file) (dired root)))
      (with-selected-window term-win
        (my/ide-terminal root))
      ;; Help, magit and the like open in the editor, not over the output.
      (set-window-dedicated-p term-win 'my/ide)
      (my/ide-tab-show 'explorer)
      (my/ide-tab-show 'ai)
      (select-window editor-win)))

  (defun my/ide-zen-toggle ()
    "Switch this IDE window between the zen layout and the usual one.
Anywhere else, open this project's IDE window (SPC a i i) in zen."
    (interactive)
    (unless (frame-parameter nil 'my/ide)
      (my/ide-open)
      (set-frame-parameter nil 'my/ide-zen nil)) ; so the switch below turns zen on
    (when (my/merge-control-window)
      (user-error "Finish or quit the 3-way merge first (q in its control panel)"))
    (let ((zen (not (frame-parameter nil 'my/ide-zen))))
      (set-frame-parameter nil 'my/ide-zen zen)
      (my/ide-reset-ide-layout)
      (message (if zen
                   "Zen: code | output (SPC a i r runs). SPC a i z: the usual layout"
                 "The usual IDE layout. SPC a i z: zen"))))

  ;; Right-click.
  (defun my/ide-ai-name ()
    "What the AI pane shows here, for menus."
    (pcase (frame-parameter nil 'my/ide-ai)
      ("copilot" "Copilot")
      ("personalserver" "AI chat")
      (_ "Claude")))

  (defun my/ide-pane-items ()
    "Menu items to show / hide the panes, as (LABEL . COMMAND)."
    (let ((ai (my/ide-ai-window)))
      (delq nil
            (list (cons (format (if ai "Hide %s" "Show %s") (my/ide-ai-name))
                        #'my/ide-ai-toggle)
                  (and ai (cons (format "%s wider / narrower" (my/ide-ai-name))
                                #'my/ide-ai-wider))
                  (cons (if (my/ide-explorer-window) "Hide explorer" "Show explorer")
                        #'my/ide-explorer-toggle)
                  (and (eq (my/ide-layout-kind) 'ide)
                       (cons (if (frame-parameter nil 'my/ide-zen) "Usual layout" "Zen layout")
                             #'my/ide-zen-toggle))
                  (and (my/ide-layout-kind)
                       (cons "Reset layout" #'my/ide-reset-layout))))))

  (defun my/ide-pane-menu (event)
    "Right-click on a mode line or between windows: show / hide the panes,
or close this window (what right-click on a mode line did before)."
    (interactive "e")
    (let* ((win (posn-window (event-start event)))
           (choice (x-popup-menu
                    event (list "Panes"
                                (cons "" (append (my/ide-pane-items)
                                                 (list "--" (cons "Close this window" 'close))))))))
      (cond ((eq choice 'close)
             (if (and (windowp win) (not (one-window-p t (window-frame win))))
                 (delete-window win)
               (message "It's the only window")))
            ((commandp choice) (call-interactively choice)))))
  (global-set-key [mode-line mouse-3] #'my/ide-pane-menu)
  (global-set-key [vertical-line mouse-3] #'my/ide-pane-menu)
  (global-set-key [right-divider mouse-3] #'my/ide-pane-menu)

  (defun my/ide-context-menu (menu _click)
    "Right-click in a buffer (`context-menu-mode'): the pane items at the end."
    (define-key-after menu [my-ide-panes-sep] menu-bar-separator)
    (dolist (item (my/ide-pane-items))
      (define-key-after menu (vector (cdr item)) `(menu-item ,(car item) ,(cdr item))))
    menu)
  (add-hook 'context-menu-functions #'my/ide-context-menu 90)

  (spacemacs/set-leader-keys
    "aie" #'my/ide-explorer-toggle
    "aiw" #'my/ide-ai-wider
    "ail" #'my/ide-reset-layout
    "aiz" #'my/ide-zen-toggle)

  ;; ---- ide-mode: C, build / run / debug (SPC a i b, r, d) --------------------
  ;; What a project is decides how it builds:
  ;;   ccs   a Code Composer Studio project (.ccsproject): CCS 12.8.1 builds
  ;;         it without its window (ide/ccs.sh), r loads it onto the board
  ;;         and runs it; C2000 has no gdb, so d offers the CCS window
  ;;   make  a Makefile: make; r runs `make run', with FILE=the file you're
  ;;         in when it's a C or C++ (.cpp) file (a Makefile that knows FILE
  ;;         runs that one)
  ;;   file  anything else: the C file you're in, with gcc, into NAME.out
  ;; b shows the compiler's messages in a list: RET or SPC e n jumps to each
  ;; error (TI's "file", line N: error #… too). r runs in the IDE's terminal,
  ;; so the program can read what you type. d starts gdb with its windows
  ;; (breakpoints, locals, stack); M-x gdb-restore-windows tidies them.
  (defun my/repo-file (name)
    "NAME (like \"ide/ccs.sh\") in this repo, next to home/."
    (let ((file (expand-file-name
                 (concat "../" name)
                 (file-name-directory (file-truename dotspacemacs-filepath)))))
      (if (file-exists-p file) file
        (expand-file-name name "~/git/personalemacs"))))

  (defun my/ide-kind (root)
    "How ROOT builds: `ccs', `make' or `file'."
    (cond ((file-exists-p (expand-file-name ".ccsproject" root)) 'ccs)
          ((cl-some (lambda (f) (file-exists-p (expand-file-name f root)))
                    '("Makefile" "makefile" "GNUmakefile"))
           'make)
          (t 'file)))

  (defun my/ide-c-file ()
    "The C file in this buffer, or a hint to open one."
    (let ((file (buffer-file-name)))
      (unless (and file (string-match-p "\\.c\\'" file))
        (user-error "Open the .c file to build first (or add a Makefile)"))
      file))

  (defun my/ide-c-out (file)
    "Where gcc puts FILE's program: NAME.out next to it."
    (concat (file-name-sans-extension file) ".out"))

  ;; A terminal (Claude's eat, ansi-term) sizes itself to the smallest window
  ;; showing it. The Emacs server's hidden first frame ("F1", on the
  ;; initial terminal) can end up showing Claude after SPC q r; it's never
  ;; seen, but its 23 rows made Claude draw only 23 rows in a taller pane,
  ;; leaving the bottom blank. Windows on that frame don't count.
  (defun my/process-window-size (process windows)
    "`window-adjust-process-window-size-smallest' over the WINDOWS on the
selected frame (any frame if none is), leaving out the hidden initial frame
\(unless that's all there is).
A terminal also shown in a small window on another frame (a 10-row copy in
the plain Emacs frame) would otherwise shrink to it, and the IDE pane would
show stale output from the top with the last lines cut off. Largest isn't
the fix: it takes the height and the width from different windows."
    (let* ((visible (or (cl-remove-if
                         (lambda (w)
                           (equal (terminal-name (frame-terminal (window-frame w)))
                                  "initial_terminal"))
                         windows)
                        windows))
           (here (cl-remove-if-not
                  (lambda (w) (eq (window-frame w) (selected-frame))) visible)))
      (window-adjust-process-window-size-smallest process (or here visible))))

  (setq window-adjust-process-window-size-function #'my/process-window-size)

  ;; gcc marks warning names as clickable links (an OSC 8 escape code).
  ;; ansi-term can't read those: it swallows the rest of the line and then
  ;; garbles what the program prints. GCC_URLS=no turns the links off for
  ;; everything started from Emacs.
  (setenv "GCC_URLS" "no")

  (defun my/ide-gcc-command (file)
    "The gcc command that builds FILE, run from FILE's folder."
    (format "gcc -std=c11 -Wall -Wextra -g -o %s %s"
            (shell-quote-argument (file-name-nondirectory (my/ide-c-out file)))
            (shell-quote-argument (file-name-nondirectory file))))

  (defun my/ide-compile-plan (root kind &optional file)
    "(DIRECTORY . COMMAND) that builds ROOT of KIND (FILE for `file')."
    (pcase kind
      ;; TI's messages name files relative to the Debug folder.
      ('ccs (cons (file-name-as-directory (expand-file-name "Debug" root))
                  (format "%s build %s"
                          (shell-quote-argument (my/repo-file "ide/ccs.sh"))
                          (shell-quote-argument (directory-file-name root)))))
      ('make (cons root "make -k"))
      ('file (cons (file-name-directory file) (my/ide-gcc-command file)))))

  (defun my/ide-run-plan (root kind &optional file)
    "(DIRECTORY . COMMAND) that builds and runs ROOT of KIND, in a shell."
    (pcase kind
      ('ccs (let ((script (shell-quote-argument (my/repo-file "ide/ccs.sh")))
                  (dir (shell-quote-argument (directory-file-name root))))
              (cons root (format "%s build %s && %s load %s" script dir script dir))))
      ('make (cons root (if (and file (string-match-p "\\.\\(c\\|cpp\\)\\'" file))
                            (format "make run FILE=%s"
                                    (shell-quote-argument (file-relative-name file root)))
                          "make run")))
      ('file (cons (file-name-directory file)
                   (format "%s && ./%s" (my/ide-gcc-command file)
                           (shell-quote-argument
                            (file-name-nondirectory (my/ide-c-out file))))))))

  (defun my/ide-compile ()
    "Build this project (see the notes above `my/ide-kind')."
    (interactive)
    (let* ((root (my/ide-root))
           (kind (my/ide-kind root))
           (plan (my/ide-compile-plan root kind (and (eq kind 'file) (my/ide-c-file)))))
      (save-some-buffers t (lambda () (and buffer-file-name
                                           (file-in-directory-p buffer-file-name root))))
      (make-directory (car plan) t)
      (let ((default-directory (car plan)))
        (compile (cdr plan)))))

  (defun my/ide-run-line (plan)
    "What `my/ide-run' types into the terminal for PLAN (DIRECTORY . COMMAND):
the screen cleared first. `my/ide-run' deletes the scrollback above it, so
the pane holds only this run's output. (Not ESC c: after term.el's reset,
the first line wider than the pane made it drop the rest of the output.)"
    (format "clear && cd %s && %s\n" (shell-quote-argument (car plan)) (cdr plan)))

  (defun my/ide-term-drop-scrollback (buf)
    "Delete the lines above terminal BUF's screen (earlier runs that
scrolled up), so an old warning can't pass for part of the next run. The
screen itself stays: `clear' wipes that."
    (with-current-buffer buf
      (when (and (derived-mode-p 'term-mode) (markerp term-home-marker))
        (let ((inhibit-read-only t))
          (delete-region (point-min) term-home-marker)))))

  (defun my/ide-run ()
    "Build this project and run it in the IDE's terminal, wiped first."
    (interactive)
    (let* ((root (my/ide-root))
           (kind (my/ide-kind root))
           (plan (my/ide-run-plan root kind (if (eq kind 'file) (my/ide-c-file)
                                              (buffer-file-name))))
           (win (or (my/ide-role-window 'terminal)
                    (split-window (window-main-window) -12 'below))))
      (save-some-buffers t (lambda () (and buffer-file-name
                                           (file-in-directory-p buffer-file-name root))))
      ;; gdb's panes, if open. Closing them makes the terminal taller: let it
      ;; take its new size now, or the resize lands mid-run and the prompt
      ;; overwrites the program's output.
      (when (or (my/ide-role-window 'debug-io) (my/ide-role-window 'debug-locals))
        (my/ide-debug-io-close)
        (set-window-dedicated-p win nil)
        (with-selected-window win (my/ide-terminal root))
        (redisplay t)
        (window--adjust-process-windows)
        (sit-for 0.3))                  ; the shell redraws its prompt first
      (set-window-parameter win 'my/role 'terminal)
      (set-window-dedicated-p win nil)
      (with-selected-window win
        (my/ide-terminal root))
      (set-window-dedicated-p win 'my/ide)
      (select-window win)
      (evil-insert-state)
      (my/ide-term-drop-scrollback (window-buffer win))
      (with-current-buffer (window-buffer win)
        (term-send-raw-string (my/ide-run-line plan)))))

  (defun my/ide-debug ()
    "Debug this program in gdb, with its windows. C2000: offer the CCS window."
    (interactive)
    (let* ((root (my/ide-root))
           (kind (my/ide-kind root)))
      (if (eq kind 'ccs)
          (when (y-or-n-p "C2000 has no gdb: debug it in the Code Composer Studio window? ")
            (my/ide-ccs-window))
        (let ((program (if (eq kind 'file)
                           (let* ((file (my/ide-c-file)) (out (my/ide-c-out file)))
                             (unless (file-newer-than-file-p out file)
                               (user-error "Build it first (SPC a i b): %s is missing or older than %s"
                                           (file-name-nondirectory out)
                                           (file-name-nondirectory file)))
                             out)
                         (read-file-name "Program to debug: " root nil t))))
          (my/ide-debug-start program)))))

  ;; gdb inside the IDE layout, not gdb's own six windows (those took the
  ;; whole frame, Claude's pane included). The gdb prompt goes in the output
  ;; pane (on the right in zen, at the bottom otherwise), the local
  ;; variables and the program's own output in panes under or beside it, and
  ;; the source with its arrow in the editor. SPC a i r or SPC a i l gives
  ;; the output pane back.
  (defun my/ide-debug-start (program)
    "Start gdb on PROGRAM in this IDE window's output pane, or show the one
already running there."
    (let* ((pane (or (my/ide-role-window 'terminal)
                     (split-window (window-main-window) -12 'below)))
           (gud (get-buffer (format "*gud-%s*" (file-name-nondirectory program)))))
      (setq gdb-many-windows nil
            gdb-show-main nil           ; the source shows at the first stop
            gdb-display-io-nopopup nil  ; the output pane opens on first output
            ;; Don't stop to ask about downloading debug info for libc.
            gdb-debuginfod-enable-setting nil)
      (my/ide-debug-io-close)
      (setq my/ide-gdb-locals-pending t)
      (set-window-parameter pane 'my/role 'terminal)
      (set-window-dedicated-p pane nil)
      (select-window pane)
      (if (and gud (get-buffer-process gud))
          (set-window-buffer pane gud)
        ;; A finished session's buffer: gdb can't start over in it (its old
        ;; prompts are read-only text).
        (when gud
          (let ((kill-buffer-query-functions nil)) (kill-buffer gud)))
        (let ((default-directory (file-name-directory program))
              (display-buffer-overriding-action '((display-buffer-same-window))))
          ;; A second `run' restarts the program on the same terminal, and
          ;; the old one going away hangs it up: SIGHUP, then SIGCONT, stopped
          ;; the new one before main. gdb doesn't stop for them (and keeps
          ;; SIGHUP from the program). One word per argument the way gud
          ;; splits them (a word that starts with - isn't taken for the
          ;; program's name).
          (gdb (combine-and-quote-strings
                (list "gdb" "-i=mi"
                      "--eval-command=handle SIGHUP nostop noprint nopass"
                      "--eval-command=handle SIGCONT nostop noprint pass"
                      program)))))
      (set-window-dedicated-p pane 'my/ide)
      (evil-insert-state)
      (message "gdb: break FUNCTION, run, next, p VARIABLE, continue, quit.  SPC a i r: the terminal again")))

  (defun my/ide-display-in-editor (buffer alist)
    "`display-buffer' action: BUFFER in the IDE's editor window, if this
frame is an IDE window. Where gdb shows the source it stops in."
    (when-let ((win (and (frame-parameter nil 'my/ide) (my/ide-role-window 'editor))))
      (window--display-buffer buffer win 'reuse alist)))

  (defun my/ide-display-debug-pane (buffer role)
    "Show BUFFER in the debug pane ROLE (`debug-io' for the program's
output, `debug-locals' for the local variables), split off the output pane
the first time: under it in zen (the pane is a tall column on the right),
beside it in the usual layout (a wide strip at the bottom). Only in an IDE
window; nil elsewhere."
    (when-let ((pane (and (frame-parameter nil 'my/ide) (my/ide-role-window 'terminal))))
      (let ((win (or (my/ide-role-window role)
                     (let* ((wide (not (frame-parameter nil 'my/ide-zen)))
                            (size (if wide (window-total-width pane)
                                    (window-total-height pane))))
                       (split-window pane (- (max 6 (round (* 0.4 size))))
                                     (if wide 'right 'below))))))
        (set-window-parameter win 'my/role role)
        (set-window-dedicated-p win nil)
        (prog1 (window--display-buffer buffer win 'reuse)
          (set-window-dedicated-p win 'my/ide)))))

  (defun my/ide-display-debug-io (buffer _alist)
    "`display-buffer' action: gdb's program output, BUFFER, in its pane."
    (my/ide-display-debug-pane buffer 'debug-io))

  (defun my/ide-debug-io-close ()
    "Close the panes gdb opened off the output pane (program output, locals)."
    (dolist (role '(debug-io debug-locals))
      (when-let ((win (my/ide-role-window role)))
        (delete-window win))))

  (defvar my/ide-gdb-locals-pending nil
    "Non-nil: show the locals pane the next time the program stops.")

  (defun my/ide-gdb-show-locals (&rest _)
    "On `gdb-stopped-functions': the first stop after SPC a i d opens the
locals pane (under the gdb prompt). Closed after that, it stays closed."
    (when (and my/ide-gdb-locals-pending (frame-parameter nil 'my/ide))
      (setq my/ide-gdb-locals-pending nil)
      (unless (my/ide-role-window 'debug-locals)
        (gdb-display-locals-buffer))))

  ;; Hooked into gdb's own display functions, not `display-buffer-alist':
  ;; window-purpose's `display-buffer-overriding-action' wins over that, and
  ;; sent the program output into the editor.
  (defun my/ide-gdb-display-buffer (orig buf)
    "Around `gdb-display-buffer': the program output and the locals, BUF,
in their panes off the IDE's output pane; anything else as before."
    (let ((name (buffer-name buf)))
      (or (cond ((string-prefix-p "*input/output of " name)
                 (my/ide-display-debug-pane buf 'debug-io))
                ((string-prefix-p "*locals of " name)
                 (my/ide-display-debug-pane buf 'debug-locals)))
          (funcall orig buf))))

  (defun my/ide-gdb-source-window (orig buf)
    "Around `gdb-display-source-buffer': the source gdb stops in, BUF, where
it already shows, else in the IDE's editor; outside the IDE, as before."
    (or (get-buffer-window buf)
        (my/ide-display-in-editor buf nil)
        (funcall orig buf)))

  (with-eval-after-load 'gdb-mi
    (advice-add 'gdb-display-buffer :around #'my/ide-gdb-display-buffer)
    (advice-add 'gdb-display-source-buffer :around #'my/ide-gdb-source-window)
    (add-hook 'gdb-stopped-functions #'my/ide-gdb-show-locals))

  (defun my/ide-ccs-window ()
    "Start Code Composer Studio 12.8.1 (its own window)."
    (interactive)
    (let ((exe (cl-find-if #'file-executable-p
                           (list (expand-file-name "~/ti/ccs1281/ccs/eclipse/ccstudio")
                                 "/opt/ti/ccs1281/ccs/eclipse/ccstudio"))))
      (unless exe
        (user-error "Code Composer Studio isn't installed: python3 ~/git/personalemacs/setup/setup.py --only ccs"))
      (start-process "ccstudio" nil exe)
      (message "Code Composer Studio is starting (it takes a moment)")))

  ;; TI's compiler: "../src/main.c", line 12: error #20: ...  (and warnings,
  ;; and remarks, which count as notes).
  (with-eval-after-load 'compile
    (add-to-list 'compilation-error-regexp-alist-alist
                 '(ti-cgt
                   "^\"\\([^\"\n]+\\)\", line \\([0-9]+\\): \\(?:fatal error\\|error\\|\\(warning\\)\\|\\(remark\\)\\)"
                   1 2 nil (3 . 4)))
    (add-to-list 'compilation-error-regexp-alist 'ti-cgt))

  ;; ---- Interview practice: a plain editor ----------------------------------
  ;; Files under these folders are edited like a live coding screen: colors
  ;; and indentation, but no language server (clangd), so no completion
  ;; popup, no error underlines, no argument or type hints. The compiler is
  ;; the only checker: SPC a i b / SPC a i r. The AI pane works as anywhere.
  (defvar my/minimal-dirs '("~/git/interviewPrep/")
    "Folders whose files get a plain editor.")

  (defun my/minimal-p ()
    "Non-nil if this buffer's file is under `my/minimal-dirs'."
    (and buffer-file-name
         (cl-some (lambda (dir) (file-in-directory-p buffer-file-name dir))
                  my/minimal-dirs)))

  (defun my/minimal-setup ()
    "Turn the helpers off here if this file is under `my/minimal-dirs'."
    (when (my/minimal-p)
      (when (bound-and-true-p company-mode) (company-mode -1))
      (when (bound-and-true-p flycheck-mode) (flycheck-mode -1))
      (when (bound-and-true-p flymake-mode) (flymake-mode -1))))

  (add-hook 'prog-mode-hook #'my/minimal-setup 90)
  ;; Spacemacs turns these on later; turn them straight back off.
  (add-hook 'company-mode-hook #'my/minimal-setup)
  (add-hook 'flycheck-mode-hook #'my/minimal-setup)
  (add-hook 'flymake-mode-hook #'my/minimal-setup)

  ;; The c-c++ layer starts clangd with `lsp-deferred': not in these folders.
  (defun my/minimal-no-lsp (&rest _)
    "Non-nil (skip starting lsp) in a file under `my/minimal-dirs'."
    (my/minimal-p))
  (advice-add 'lsp-deferred :before-until #'my/minimal-no-lsp)
  (advice-add 'lsp :before-until #'my/minimal-no-lsp)

  ;; ---- ide-mode: 3-way merge (SPC a i m, SPC a i M) ---------------------------
  ;; A file with merge conflicts opens in a 3-way merge (Ediff), four panes:
  ;;   yours (A)       | theirs (B)
  ;;   the result      | the ancestor (what both sides started from)
  ;; The keys go in the little control window at the bottom:
  ;;   n / p   next / previous conflict     a / b   take yours / theirs
  ;;   +       keep both                     ?       all the keys
  ;;   q       done (y to confirm): saves the result, stages it when no
  ;;           conflict is left, closes the merge's window, and puts the
  ;;           file back in the IDE's editor
  ;; It opens in a window of its own, with an analysis of the merge on the
  ;; left: see "a 3-way merge in a window of its own".
  ;; Not in a conflicted file: it asks which one (git's list of conflicts).
  ;; SPC a i M asks Claude to resolve the file's conflicts instead, and shows
  ;; its pane: it explains each choice, you check the diff.
  (defun my/ide-conflicted-files (root)
    "Files in ROOT's repo with merge conflicts, relative to the repo's top."
    (let ((default-directory (file-name-as-directory root)))
      (with-temp-buffer
        (when (eql 0 (process-file "git" nil t nil
                                   "diff" "--name-only" "--diff-filter=U"))
          (split-string (buffer-string) "\n" t)))))

  (defun my/ide-conflict-file (root)
    "This buffer's file if it has conflicts, else one picked from ROOT's."
    (let ((top (or (locate-dominating-file root ".git")
                   (user-error "%s isn't in a git repo" (abbreviate-file-name root))))
          (files (my/ide-conflicted-files root)))
      (unless files
        (user-error "No merge conflicts in %s" (abbreviate-file-name root)))
      (let ((here (and buffer-file-name
                       (file-relative-name buffer-file-name top))))
        (expand-file-name
         (if (member here files) here
           (completing-read "3-way merge which file? " files nil t))
         top))))

  (defun my/ide-merge ()
    "3-way merge of a conflicted file: yours, theirs, their ancestor, the result."
    (interactive)
    (let* ((root (my/ide-root))
           (file (my/ide-conflict-file root)))
      (require 'magit)
      (set-frame-parameter nil 'my/ide-merging file)
      ;; From a buffer of its own: magit closes FILE's buffer first, and the
      ;; folder bound in it would go with it (Emacs would carry on in some
      ;; other buffer's folder).
      (with-temp-buffer
        (setq default-directory (file-name-directory file))
        (magit-ediff-resolve-all (file-relative-name file (magit-toplevel))))))

  (defun my/ide-merge-done ()
    "After a 3-way merge: magit's FILE.ORIG backup gone once no conflict is
left, the merge's own window closed (`my/merge-in-frame'), and after
SPC a i m the file back in the editor."
    (let* ((frame (selected-frame))
           (origin (frame-parameter frame 'my/merge-origin))
           (home (if (frame-live-p origin) origin frame))
           (file (frame-parameter frame 'my/ide-merging)))
      (when file
        (set-frame-parameter frame 'my/ide-merging nil)
        (let ((orig (concat file ".ORIG")))
          (when (and (file-exists-p orig)
                     (not (with-temp-buffer
                            (insert-file-contents file)
                            (re-search-forward "^<<<<<<< " nil t))))
            (delete-file orig))))
      (when (frame-live-p origin)
        ;; Once Ediff is done with it.
        (run-at-time 0 nil (lambda ()
                             (when (frame-live-p frame) (delete-frame frame))
                             (when (frame-live-p origin) (select-frame-set-input-focus origin)))))
      (when file
        (cl-flet ((show ()
                    (when-let ((win (my/ide-role-window 'editor)))
                      (set-window-buffer win (find-file-noselect file))
                      (select-window win))))
          (if (eq home frame) (show)
            (with-selected-frame home (show)))))))
  (with-eval-after-load 'magit-ediff
    (add-hook 'magit-ediff-quit-hook #'my/ide-merge-done t))

  ;; Each pane of a 3-way merge says what it is, in a line along its top:
  ;;   A       CURRENT, yours (outgoing): the branch you're on
  ;;   B       INCOMING, theirs: the branch (or commit) coming in
  ;;   BASE    the ancestor: where both sides started from
  ;;   RESULT  what q saves: which file, what is merging into what, how many
  ;;           conflicts are left, which difference you're on
  ;; A, B and BASE also give the branch, the file, and who last changed the
  ;; file on that side (its owner), when, in which commit. Hover over a label
  ;; for all of it, with the e-mail and the date. Each side has a colour:
  ;; A blue, B purple, BASE amber, RESULT teal. Any 3-way merge of a file
  ;; git is merging gets them: SPC a i m, or e in magit.
  (defvar-local my/merge-control nil
    "In a pane of a 3-way merge: its Ediff control buffer.")
  (defvar-local my/merge-conflicts nil
    "In the merge result: (TICK . COUNT), conflict markers left at TICK.")

  (defun my/git-lines (root &rest args)
    "Output lines of git ARGS run in ROOT; nil when it fails."
    (let ((default-directory (file-name-as-directory root)))
      (apply #'process-lines-ignore-status "git" args)))

  (defun my/merge-sides (root)
    "What git is merging in ROOT, or nil. A plist:
  :op                 merge, cherry-pick or revert
  :ours :theirs       the two sides' commits
  :base :base-short   the merge base, and its short hash
  :ours-name :theirs-name  their branch names, else short hashes"
    (let* ((gitdir (car (my/git-lines root "rev-parse" "--absolute-git-dir")))
           (found (and gitdir
                       (cl-find-if (lambda (x) (file-exists-p (expand-file-name (cdr x) gitdir)))
                                   '(("merge" . "MERGE_HEAD")
                                     ("cherry-pick" . "CHERRY_PICK_HEAD")
                                     ("revert" . "REVERT_HEAD"))))))
      (when found
        (let* ((ours (car (my/git-lines root "rev-parse" "HEAD")))
               (theirs (car (my/git-lines root "rev-parse" (cdr found))))
               (base (car (my/git-lines root "merge-base" "HEAD" theirs)))
               (msg (expand-file-name "MERGE_MSG" gitdir))
               (msg-branch
                (and (equal (car found) "merge") (file-readable-p msg)
                     (with-temp-buffer
                       (insert-file-contents msg)
                       (and (looking-at "Merge \\(?:remote-tracking \\)?branch '\\([^']+\\)'")
                            (match-string 1))))))
          (list :op (car found) :ours ours :theirs theirs
                :base base
                :base-short (and base (car (my/git-lines root "rev-parse" "--short" base)))
                :ours-name (or (car (my/git-lines root "symbolic-ref" "--short" "-q" "HEAD"))
                               (car (my/git-lines root "rev-parse" "--short" "HEAD")))
                :theirs-name (or msg-branch
                                 (car (my/git-lines root "name-rev" "--name-only"
                                                    "--no-undefined" theirs))
                                 (car (my/git-lines root "rev-parse" "--short" theirs))))))))

  (defun my/merge-file-commit (root rev file)
    "The last commit in REV that changed FILE, as a list:
(HASH AUTHOR EMAIL AGO DATE SUBJECT). Nil if there is none."
    (when rev
      (let ((line (car (my/git-lines root "log" "-1" "--date=format:%Y-%m-%d %H:%M"
                                     "--format=%h%x1f%an%x1f%ae%x1f%ar%x1f%ad%x1f%s"
                                     rev "--" file))))
        (and line (split-string line "\x1f")))))

  (defun my/ml-text (s)
    "S, safe in a header line: % is a code there, so it's doubled."
    (string-replace "%" "%%" (or s "")))

  (defun my/merge-tag (tag face)
    "TAG as a coloured block in FACE (`my/merge-yours'...)."
    (propertize (format " %s " tag) 'face `(:inherit ,face :weight bold)))

  (defun my/merge-pane-label (tag face what branch file commit)
    "The label for a side's pane: TAG in FACE, WHAT it is, its BRANCH, the
FILE, and COMMIT (from `my/merge-file-commit'): who changed FILE last, when."
    (pcase-let ((`(,hash ,author ,email ,ago ,date ,subject) commit))
      (propertize
       (concat (my/merge-tag tag face)
               (propertize (format " %s " what) 'face 'bold)
               (my/ml-text (format "│ %s │ %s" branch file))
               (and commit (my/ml-text (format " │ %s, %s │ %s %s" author ago hash subject))))
       'help-echo
       (concat what "\nbranch: " branch "\nfile: " file
               (if commit
                   (format "\nlast changed by %s <%s>\non %s (%s), commit %s:\n  %s"
                           author email date ago hash subject)
                 "\n(not in this side's history)")))))

  (defun my/merge-progress ()
    "In the merge result: conflicts left, and which difference Ediff is on."
    (let ((left (if (eq (car my/merge-conflicts) (buffer-modified-tick))
                    (cdr my/merge-conflicts)
                  (let ((n (save-restriction
                             (widen)
                             (how-many "^<<<<<<< " (point-min) (point-max)))))
                    (setq my/merge-conflicts (cons (buffer-modified-tick) n))
                    n))))
      (concat
       (if (zerop left) " │ no conflicts left"
         (format " │ %d conflict%s left" left (if (= left 1) "" "s")))
       (when (buffer-live-p my/merge-control)
         (with-current-buffer my/merge-control
           (let ((i ediff-current-difference) (n ediff-number-of-differences))
             (format " │ difference %s of %d"
                     (if (and (numberp i) (<= 0 i) (< i n)) (1+ i) "-") n)))))))

  (defun my/merge-set-label (buffer control format)
    "Show FORMAT along the top of BUFFER, a pane of the merge in CONTROL."
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        (setq my/merge-control control
              header-line-format format))))

  (defvar smerge-ediff-buf)

  (defun my/merge-file ()
    "In a merge's control buffer: the file being merged, or nil if not
known (yet). magit's \"resolve all\" (SPC a i m) merges into the file's
own buffer; smerge's (magit's e, \"resolve rest\") into a buffer of its
own, and it notes the file's buffer only once the merge has started."
    (cond ((and (buffer-live-p ediff-buffer-C) (buffer-file-name ediff-buffer-C)))
          ((and (boundp 'smerge-ediff-buf) (buffer-live-p smerge-ediff-buf))
           (buffer-file-name smerge-ediff-buf))))

  (defun my/merge-file-or-later (fn)
    "`my/merge-file'. Not known yet: nil, and FN runs again in this control
buffer just after the merge has started, once it is."
    (or (my/merge-file)
        (let ((control (current-buffer)))
          (run-at-time 0 nil (lambda ()
                               (when (and (buffer-live-p control)
                                          (with-current-buffer control (my/merge-file)))
                                 (with-current-buffer control (funcall fn)))))
          nil)))

  (defun my/merge-labels ()
    "In a 3-way merge of a file git is merging: a label on each pane.
Runs in Ediff's control buffer when the merge starts."
    (when-let* ((_ ediff-merge-job)
                (file (my/merge-file-or-later #'my/merge-labels))
                (root (my/git-root (file-name-directory file)))
                (sides (my/merge-sides root)))
      (let* ((rel (file-relative-name file root))
             (control (current-buffer))
             (ours (plist-get sides :ours-name))
             (theirs (plist-get sides :theirs-name))
             (incoming (pcase (plist-get sides :op)
                         ("cherry-pick" "INCOMING · the commit being cherry-picked")
                         ("revert" "INCOMING · the commit being reverted")
                         (_ "INCOMING · theirs"))))
        (my/merge-set-label
         ediff-buffer-A control
         (my/merge-pane-label "A" 'my/merge-yours "CURRENT · yours (outgoing)" ours rel
                              (my/merge-file-commit root (plist-get sides :ours) rel)))
        (my/merge-set-label
         ediff-buffer-B control
         (my/merge-pane-label "B" 'my/merge-theirs incoming theirs rel
                              (my/merge-file-commit root (plist-get sides :theirs) rel)))
        (my/merge-set-label
         ediff-ancestor-buffer control
         (my/merge-pane-label "BASE" 'my/merge-base
                              "ANCESTOR · where both started"
                              (format "merge base %s" (or (plist-get sides :base-short) "none"))
                              rel (my/merge-file-commit root (plist-get sides :base) rel)))
        (with-current-buffer ediff-buffer-C
          (font-lock-add-keywords nil my/merge-marker-keywords 'append)
          (font-lock-flush))
        (my/merge-set-label
         ediff-buffer-C control
         (list (my/merge-tag "RESULT" 'my/merge-result)
               (my/merge-nav control)   ; first, so a narrow pane still shows it
               (propertize
                (concat (propertize (my/ml-text (format " %s " rel)) 'face 'bold)
                        (my/ml-text (format "│ %s → %s │ q saves it" theirs ours)))
                'help-echo (format "The merged file: q saves it to %s\n(and stages it once no conflict is left).\nMerging %s into %s."
                                   file theirs ours))
               '(:eval (my/merge-progress))))
        (add-hook 'post-command-hook #'my/merge-buttons-refresh nil t)
        (my/merge-buttons-refresh))))

  (defun my/merge-labels-off ()
    "When the merge ends: the labels and buttons go (the result is the file's
buffer now)."
    (mapc #'delete-overlay my/merge-buttons)
    (setq my/merge-buttons nil)
    (dolist (buf (list ediff-buffer-A ediff-buffer-B ediff-buffer-C ediff-ancestor-buffer))
      (when (and (buffer-live-p buf) (buffer-local-value 'my/merge-control buf))
        (with-current-buffer buf
          (when (eq buf ediff-buffer-C)
            (font-lock-remove-keywords nil my/merge-marker-keywords)
            (font-lock-flush))
          (kill-local-variable 'header-line-format)
          (kill-local-variable 'my/merge-control)
          (kill-local-variable 'my/merge-conflicts)))))

  (add-hook 'ediff-startup-hook #'my/merge-labels)
  (add-hook 'ediff-cleanup-hook #'my/merge-labels-off)

  ;; Magit (Dec 2026) hands Ediff its conflict-marker pattern quoted where it
  ;; meant a backquote, so the pattern holds unevaluated (format ...) forms
  ;; and Ediff can't write markers. A conflict then silently starts in the
  ;; RESULT as your side only, and q saves and stages that: the incoming side
  ;; is dropped without you choosing it. When the pattern is broken, use
  ;; git's markers and put each conflict in the result with both sides.
  (defun my/merge-pattern-ok-p (pattern)
    "Non-nil if PATTERN is a valid `ediff-combination-pattern'."
    (and (listp pattern) (>= (length pattern) 5) (cl-oddp (length pattern))
         (cl-loop for (delim spec) on pattern by #'cddr
                  always (and (stringp delim)
                              (or (null spec) (memq spec '(A B Ancestor)))))))

  (defun my/merge-fix-markers ()
    "At the start of a merge: if the marker pattern is broken, put git's
markers around each conflict in the result. Runs in Ediff's control buffer."
    (when (and ediff-merge-job
               (not (my/merge-pattern-ok-p ediff-combination-pattern)))
      (let* ((file (my/merge-file))
             (root (and file (my/git-root (file-name-directory file))))
             (sides (and root (my/merge-sides root))))
        (setq-local ediff-combination-pattern
                    (append (list "<<<<<<< HEAD" 'A)
                            (and ediff-merge-with-ancestor-job
                                 (list (format "||||||| %s" (or (plist-get sides :base-short) "base"))
                                       'Ancestor))
                            (list "=======" 'B
                                  (format ">>>>>>> %s" (or (plist-get sides :theirs-name) "theirs")))))
        (dotimes (n ediff-number-of-differences)
          (when (equal (ediff-get-state-of-merge n) "combined")
            (ediff-combine-diffs (1+ n) 'batch))))))
  ;; Before the labels, so RESULT's count of conflicts sees the markers.
  (add-hook 'ediff-startup-hook #'my/merge-fix-markers -50)

  ;; ---- ide-mode: a 3-way merge in a window of its own -------------------------
  ;; Every 3-way merge of a file git is merging (SPC a i m, or e / m / M in
  ;; magit) opens in a new window (frame), maximized, with an analysis down
  ;; the left (i in the control panel hides / shows it):
  ;;   WHAT'S HAPPENING  what is coming into what, where the two split, which
  ;;                     files conflict and which merged cleanly
  ;;   A · CURRENT / B · INCOMING  each side: its branch on GitHub (ahead /
  ;;                     behind), its commits since the split, each one
  ;;                     ✓ on GitHub or ↑ not pushed, ◆ on the ones that
  ;;                     changed this file
  ;;   THIS FILE         what each side did to it, how many differences are
  ;;                     real conflicts (you choose) and how many one side
  ;;                     made alone (already taken)
  ;;   WATCH OUT         GitHub ahead of you, incoming commits only on this
  ;;                     computer, an old fetch...
  ;;   WHEN YOU'RE DONE  what q does, what's left, what git push will send
  ;; Its top line follows the merge: conflicts left, which difference.
  ;; When the merge ends (q), its window closes and you're back where you were.
  (defvar my/merge-new-frame t
    "Non-nil: 3-way merges open in a window (frame) of their own.")

  (defun my/merge-in-frame (fn &rest args)
    "Around magit's 3-way merge commands: FN with ARGS, in a new window."
    (let* ((origin (selected-frame))
           (dir default-directory)
           (frame (and my/merge-new-frame (not noninteractive)
                       (not (frame-parameter origin 'my/merge-origin))
                       (my/view-frame (format "Merge: %s" (if (stringp (car args)) (car args) "conflicts"))
                                      `(my/merge-origin . ,origin)))))
      (if (not frame)
          (apply fn args)
        ;; SPC a i m's note of the file goes along, for `my/ide-merge-done'.
        (set-frame-parameter frame 'my/ide-merging (frame-parameter origin 'my/ide-merging))
        (set-frame-parameter origin 'my/ide-merging nil)
        (select-frame-set-input-focus frame)
        (condition-case err
            (with-temp-buffer
              (setq default-directory dir)
              (apply fn args))
          ((debug error)
           (when (frame-live-p frame) (delete-frame frame))
           (select-frame-set-input-focus origin)
           (signal (car err) (cdr err)))))))
  (with-eval-after-load 'magit-ediff
    (advice-add 'magit-ediff-resolve-all :around #'my/merge-in-frame)
    (advice-add 'magit-ediff-resolve-rest :around #'my/merge-in-frame))

  (defvar-local my/merge-analysis-control nil
    "In a merge's analysis: the merge's Ediff control buffer.")

  (defface my/merge-analysis-head '((t :weight bold :foreground "#e6e9ef" :height 1.05))
    "A section's title in a merge's analysis.")

  (defun my/merge-diff-counts ()
    "In a merge's control buffer: (ALL CONFLICTS YOURS-ONLY THEIRS-ONLY),
its differences: all, both sides changed, only yours, only theirs."
    (let ((c 0) (a 0) (b 0))
      (dotimes (n ediff-number-of-differences)
        (pcase (ediff-get-state-of-merge n)
          ("combined" (cl-incf c))
          ((or "default-A" "prefer-A") (cl-incf a))
          ((or "default-B" "prefer-B") (cl-incf b))))
      (list ediff-number-of-differences c a b)))

  (defun my/merge-commits (root range file unpushed &optional limit)
    "The commits in RANGE, newest first, at most LIMIT (12), as plists:
:hash :short :author :ago :subject, :where (`pushed', `unpushed' or
`local', see `my/git-view-where' with UNPUSHED) and :touches (it changed FILE)."
    (let ((touching (my/git-lines root "rev-list" range "--" file)))
      (mapcar (lambda (line)
                (pcase-let ((`(,hash ,short ,author ,ago ,subject) (split-string line "\x1f")))
                  (list :hash hash :short short :author author :ago ago :subject subject
                        :where (my/git-view-where hash unpushed)
                        :touches (and (member hash touching) t))))
              (my/git-lines root "log" (format "-%d" (or limit 12))
                            "--format=%H%x1f%h%x1f%an%x1f%ar%x1f%s" range))))

  (defun my/merge-count (root &rest args)
    "git rev-list --count ARGS, as a number (0 when it fails)."
    (string-to-number (or (car (apply #'my/git-lines root "rev-list" "--count" args)) "0")))

  (defun my/merge-numstat (root from to file)
    "(PLUS MINUS): lines FILE gained and lost from commit FROM to TO."
    (let ((line (car (my/git-lines root "diff" "--numstat" from to "--" file))))
      (if (and line (string-match "\\`\\([0-9]+\\)\t\\([0-9]+\\)" line))
          (list (string-to-number (match-string 1 line)) (string-to-number (match-string 2 line)))
        (list 0 0))))

  (defun my/merge-github-line (root branch tip no-remote)
    "Where BRANCH (its commit TIP) stands on GitHub, as one line of text."
    (let* ((upstream (and branch
                          (car (my/git-lines root "rev-parse" "--abbrev-ref" "--symbolic-full-name"
                                             (concat branch "@{upstream}")))))
           (counts (and upstream
                        (split-string (or (car (my/git-lines root "rev-list" "--left-right" "--count"
                                                             (format "%s...%s" tip upstream)))
                                          "0\t0"))))
           (ahead (string-to-number (or (car counts) "0")))
           (behind (string-to-number (or (cadr counts) "0")))
           (holders (and (not upstream) (not no-remote)
                         (my/git-lines root "branch" "-r" "--contains" tip))))
      (cond (no-remote "   This repo has no remote: nothing is on GitHub.\n")
            (upstream
             (concat (format "   On GitHub as %s: " upstream)
                     (if (and (zerop ahead) (zerop behind))
                         "the same (as of the last fetch).\n"
                       (concat (if (> ahead 0)
                                   (propertize (format "%d ahead (not pushed)" ahead)
                                               'face '(:foreground "#4a9eff" :weight bold))
                                 "0 ahead")
                               ", "
                               (if (> behind 0)
                                   (propertize (format "%d behind" behind)
                                               'face '(:foreground "#e2c08d" :weight bold))
                                 "0 behind")
                               ".\n"))))
            (holders (format "   On GitHub: in %s.\n"
                             (string-join (seq-take (mapcar #'string-trim holders) 3) ", ")))
            (t (propertize "   Not on GitHub: only this computer has it.\n"
                           'face '(:foreground "#e2c08d" :weight bold))))))

  (defun my/merge-analysis-commit-lines (commits total)
    "COMMITS (from `my/merge-commits') one per line, of TOTAL."
    (concat
     (mapconcat
      (lambda (c)
        (concat "    " (my/git-view-pill (plist-get c :where)) " "
                (propertize (plist-get c :short) 'face '(:foreground "#e2c08d")
                            'help-echo (format "%s\n%s, %s" (plist-get c :subject)
                                               (plist-get c :author) (plist-get c :ago)))
                " " (truncate-string-to-width (plist-get c :subject) 38 nil nil "…")
                (propertize (format "  %s" (plist-get c :ago)) 'face '(:foreground "#8b95a7"))
                (if (plist-get c :touches)
                    (propertize "  ◆ this file" 'face '(:foreground "#4fc1b0" :weight bold)
                                'help-echo "This commit changed the file you're merging")
                  "")
                "\n"))
      commits "")
     (if (> total (length commits))
         (propertize (format "    … and %d more\n" (- total (length commits))) 'face '(:foreground "#8b95a7"))
       "")))

  (defun my/merge-where-counts (commits)
    "How many of COMMITS are pushed and not, in words."
    (let ((up (cl-count-if (lambda (c) (memq (plist-get c :where) '(unpushed local))) commits))
          (on (cl-count 'pushed commits :key (lambda (c) (plist-get c :where)))))
      (cond ((null commits) "")
            ((zerop up) " · all on GitHub")
            ((zerop on) (if (eq (plist-get (car commits) :where) 'local)
                            " · no remote" " · none on GitHub"))
            (t (format " · %d not pushed, %d on GitHub" up on)))))

  (defun my/merge-analysis-text (root rel sides counts)
    "The analysis of the merge of REL in ROOT. SIDES: `my/merge-sides'.
COUNTS: `my/merge-diff-counts'."
    (let* ((op (plist-get sides :op))
           (ours (plist-get sides :ours)) (theirs (plist-get sides :theirs))
           (base (plist-get sides :base))
           (a (plist-get sides :ours-name)) (b (plist-get sides :theirs-name))
           (dim '(:foreground "#8b95a7"))
           (warn '(:foreground "#e2c08d" :weight bold))
           (gitdir (car (my/git-lines root "rev-parse" "--absolute-git-dir")))
           (fetch (and gitdir (expand-file-name "FETCH_HEAD" gitdir)))
           (fetched (and fetch (file-exists-p fetch)
                         (float-time (time-since (file-attribute-modification-time
                                                  (file-attributes fetch))))))
           (no-remote (null (my/git-lines root "remote")))
           (unpushed-a (my/git-view-unpushed root ours))
           (unpushed-b (my/git-view-unpushed root theirs))
           (merge (equal op "merge"))
           (range-a (and base (format "%s..%s" base ours)))
           (range-b (if (and merge base) (format "%s..%s" base theirs) (format "%s^!" theirs)))
           (n-a (if range-a (my/merge-count root range-a) 0))
           (n-b (my/merge-count root range-b))
           (commits-a (and range-a merge (my/merge-commits root range-a rel unpushed-a)))
           (commits-b (my/merge-commits root range-b rel unpushed-b))
           (upstream (car (my/git-lines root "rev-parse" "--abbrev-ref"
                                        "--symbolic-full-name" "@{upstream}")))
           (ahead-behind (and upstream
                              (split-string (or (car (my/git-lines root "rev-list" "--left-right" "--count"
                                                                   "HEAD...@{upstream}"))
                                                "0\t0"))))
           (ahead (string-to-number (or (car ahead-behind) "0")))
           (behind (string-to-number (or (cadr ahead-behind) "0")))
           (b-remotes (seq-remove (lambda (n) (string-suffix-p "/HEAD" n))
                                  (my/git-lines root "for-each-ref" "--points-at" theirs
                                                "--format=%(refname:short)" "refs/remotes")))
           (b-unpushed (if no-remote 0 (my/merge-count root range-b "--not" "--remotes")))
           (conflicted (my/ide-conflicted-files root))
           (clean (seq-difference (my/git-lines root "diff" "--cached" "--name-only") conflicted))
           (stat-a (if base (my/merge-numstat root base ours rel) '(0 0)))
           (stat-b (if base (my/merge-numstat root base theirs rel) '(0 0)))
           (touch-a (if range-a (my/merge-count root range-a "--" rel) 0))
           (touch-b (my/merge-count root range-b "--" rel))
           (send (and merge (if upstream
                                (my/merge-count root ours theirs "--not" "@{upstream}")
                              (my/merge-count root ours theirs "--not" "--remotes"))))
           (warnings nil))
      (cl-flet ((head (&rest parts)
                  (concat "\n "
                          (mapconcat (lambda (p) (if (get-text-property 0 'face p) p
                                                   (propertize p 'face 'my/merge-analysis-head)))
                                     parts "")
                          "\n"))
                (tag (s face) (my/merge-tag s face))
                (plural (n s) (format "%d %s%s" n s (if (= n 1) "" "s"))))
        (when (and upstream (> behind 0))
          (push (format "GitHub has %s on %s that you don't have yet (as of the last fetch). After this merge, git pull brings them in and may conflict again."
                        (plural behind "commit") upstream)
                warnings))
        (when (> b-unpushed 0)
          (push (format "%s of %s's commits %s on GitHub: only this computer has %s. Pushing %s after the merge publishes %s too."
                        (if (= b-unpushed n-b) (if (= n-b 1) "The one" (format "All %d" n-b))
                          (format "%d" b-unpushed))
                        b (if (= b-unpushed 1) "isn't" "aren't")
                        (if (= b-unpushed 1) "it" "them") a (if (= b-unpushed 1) "it" "them"))
                warnings))
        (when (and fetched (> fetched (* 3 86400)) (not no-remote))
          (push (format "Last git fetch was %d days ago: what's \"on GitHub\" here may be out of date. Run git fetch for a fresh look."
                        (floor fetched 86400))
                warnings))
        (when (and merge (> (nth 1 counts) 0) (zerop touch-a))
          (push "Your side never changed this file since the split, yet it conflicts: a rename or a change made on both sides by a cherry-pick? Check the history (git log --merge)." warnings))
        (concat
         (propertize (format " ◆ 3-WAY MERGE  %s \n" rel)
                     'face '(:background "#4fc1b0" :foreground "#111111" :weight bold :extend t))
         (head "WHAT'S HAPPENING")
         (pcase op
           ("merge"
            (concat "   git merge: bringing " (tag "B" 'my/merge-theirs) " " (propertize b 'face 'bold)
                    (if b-remotes (propertize (format " (= %s)" (string-join b-remotes ", ")) 'face dim) "")
                    "\n   into " (tag "A" 'my/merge-yours) " " (propertize a 'face 'bold) ", the branch you're on.\n"
                    (format "   They split at %s %s\n" (tag "BASE" 'my/merge-base)
                            (if base (my/git-view-rev-label root base) "(no common commit)"))
                    (format "   Since then: %s on %s, %s on %s.\n" (plural n-a "commit") a (plural n-b "commit") b)))
           ("cherry-pick"
            (concat "   git cherry-pick: copying commit " (tag "B" 'my/merge-theirs) " "
                    (my/git-view-rev-label root theirs) "\n   onto " (tag "A" 'my/merge-yours) " "
                    (propertize a 'face 'bold) ", the branch you're on.\n"))
           (_
            (concat "   git revert: undoing commit " (tag "B" 'my/merge-theirs) " "
                    (my/git-view-rev-label root theirs) "\n   on " (tag "A" 'my/merge-yours) " "
                    (propertize a 'face 'bold) ", the branch you're on.\n")))
         "   Git combined everything it could. Where both sides changed the same lines, it stopped: those are the conflicts you settle here.\n"
         (format "\n   Files with conflicts: %d\n" (length conflicted))
         (mapconcat (lambda (f)
                      (if (equal f rel)
                          (propertize (format "     ▶ %s  (this one)\n" f) 'face 'bold)
                        (format "       %s\n" f)))
                    conflicted "")
         (if clean
             (format "   Merged cleanly, already staged: %s\n"
                     (if (> (length clean) 4) (plural (length clean) "file")
                       (string-join clean ", ")))
           "")

         (head (tag "A" 'my/merge-yours) " CURRENT · yours: " a)
         (my/merge-github-line root a ours no-remote)
         (if merge
             (concat (format "   %s since the split%s\n" (plural n-a "commit") (my/merge-where-counts commits-a))
                     (my/merge-analysis-commit-lines commits-a n-a))
           "")

         (head (tag "B" 'my/merge-theirs) " INCOMING · theirs: " b)
         (my/merge-github-line root (and (my/git-lines root "rev-parse" "--verify" "-q"
                                                       (concat "refs/heads/" b))
                                         b)
                               theirs no-remote)
         (format "   %s%s\n" (if merge (concat (plural n-b "commit") " since the split") "the commit")
                 (my/merge-where-counts commits-b))
         (my/merge-analysis-commit-lines commits-b n-b)

         (head "THIS FILE: " rel)
         (if base
             (format "   Since the split: yours %s in %s · theirs %s in %s\n"
                     (my/git-view-counts (nth 0 stat-a) (nth 1 stat-a)) (plural touch-a "commit")
                     (my/git-view-counts (nth 0 stat-b) (nth 1 stat-b)) (plural touch-b "commit"))
           "")
         (format "   %s:\n" (plural (nth 0 counts) "difference"))
         (propertize (format "     %s: both sides changed the same lines, you choose\n"
                             (plural (nth 1 counts) "conflict"))
                     'face (if (> (nth 1 counts) 0) warn 'default))
         (format "     %d only yours (kept) · %d only theirs (taken)\n" (nth 2 counts) (nth 3 counts))
         (propertize "     (the pane labels say who last changed the file on each side)\n" 'face dim)

         (head "WATCH OUT")
         (if warnings
             (mapconcat (lambda (w) (concat (propertize "   ⚠ " 'face warn) w "\n")) (nreverse warnings) "")
           "   ✓ Nothing unusual.\n")

         (head "WHEN YOU'RE DONE")
         "   1. Settle each conflict in RESULT: ✔ Accept incoming, ✘ Deny, ⧉ Both (or a / b / + in the control panel).\n"
         (format "   2. q in the control panel: saves RESULT to %s, stages it once no conflict is left, and closes this window.\n" rel)
         (let ((left (length (remove rel conflicted))))
           (if (> left 0)
               (format "   3. Then the other %s: SPC a i m again.\n" (plural left "conflicted file"))
             "   3. That's the last conflicted file.\n"))
         (pcase op
           ("merge"
            (concat "   4. git commit finishes the merge."
                    (if (and send (not no-remote))
                        (format " Then git push puts %s on %s: %s from the two sides, and the merge commit.\n"
                                (plural (1+ send) "commit") (or upstream "GitHub")
                                (plural send "commit"))
                      "\n")))
           ("cherry-pick" "   4. git cherry-pick --continue makes the commit.\n")
           (_ "   4. git revert --continue makes the commit.\n"))

         (head "KEYS (in the control panel)")
         (propertize "   n / p next / previous · a / b take yours / theirs · + both\n   i this panel · c Claude · e explorer · L layout · ? all keys\n" 'face dim)))))

  (defun my/merge-analysis-live ()
    "The analysis' top line: the merge as it stands now."
    (let ((control my/merge-analysis-control))
      (if (not (buffer-live-p control))
          " the merge is over"
        (let ((result (buffer-local-value 'ediff-buffer-C control)))
          (concat " " (my/merge-tag "RESULT" 'my/merge-result)
                  (if (buffer-live-p result)
                      (my/ml-text (with-current-buffer result (my/merge-progress)))
                    ""))))))

  (defun my/merge-analysis-window ()
    "The window showing a merge's analysis in this frame, or nil."
    (cl-find-if (lambda (w) (buffer-local-value 'my/merge-analysis-control (window-buffer w)))
                (window-list nil 'nomini)))

  (defun my/merge-analysis-show ()
    "In a merge's control buffer: build its analysis and show it on the left."
    (when-let* ((_ ediff-merge-job)
                (file (my/merge-file))
                (root (my/git-root (file-name-directory file)))
                (sides (my/merge-sides root)))
      (let* ((control (current-buffer))
             (rel (file-relative-name file root))
             (text (my/merge-analysis-text root rel sides (my/merge-diff-counts)))
             (buf (get-buffer-create (format "*merge: %s*" rel))))
        (with-current-buffer buf
          (let ((inhibit-read-only t))
            (erase-buffer)
            (insert text)
            ;; A long line wraps under its own text, not at the left edge.
            (goto-char (point-min))
            (while (not (eobp))
              (when (looking-at " *\\(?:[0-9]+\\. \\|⚠ \\|▶ \\)?")
                (put-text-property (point) (line-end-position) 'wrap-prefix
                                   (make-string (- (match-end 0) (point)) ?\s)))
              (forward-line 1))
            (goto-char (point-min)))
          (special-mode)
          (setq-local my/merge-analysis-control control)
          (setq-local truncate-lines nil)
          (visual-line-mode 1)
          (setq header-line-format '(:eval (my/merge-analysis-live)))
          (when (fboundp 'evil-local-set-key)
            (evil-local-set-key 'normal "q" #'my/merge-analysis-toggle)
            (evil-local-set-key 'normal "g" #'my/merge-analysis-refresh)))
        (let ((win (display-buffer-in-side-window
                    buf `((side . left) (slot . 1)
                          (window-width . ,(max 52 (round (* 0.3 (frame-width)))))
                          (window-parameters . ((no-delete-other-windows . t)))))))
          (set-window-dedicated-p win t))
        (when-let ((w (get-buffer-window control)))
          (select-window w)))))

  (defun my/merge-analysis-start ()
    "A merge in a window of its own starts with its analysis showing.
Runs in Ediff's control buffer when the merge starts."
    (when (and ediff-merge-job (frame-parameter nil 'my/merge-origin)
               (my/merge-file-or-later #'my/merge-analysis-start))
      (condition-case err
          (my/merge-analysis-show)
        (error (message "The merge's analysis didn't open: %s" (error-message-string err))))))
  (add-hook 'ediff-startup-hook #'my/merge-analysis-start 60)

  (defun my/merge-analysis-toggle ()
    "Show or hide the merge's analysis."
    (interactive)
    (if-let ((win (my/merge-analysis-window)))
        (let ((control (buffer-local-value 'my/merge-analysis-control (window-buffer win))))
          (delete-window win)
          (when-let ((w (and (buffer-live-p control) (get-buffer-window control))))
            (select-window w)))
      (let ((control (window-buffer (or (my/merge-control-window)
                                        (user-error "Not in a 3-way merge")))))
        (with-current-buffer control (my/merge-analysis-show)))))

  (defun my/merge-analysis-refresh ()
    "Build the merge's analysis again (g in it)."
    (interactive)
    (let ((control my/merge-analysis-control))
      (unless (buffer-live-p control) (user-error "The merge is over"))
      (with-current-buffer control (my/merge-analysis-show))))

  (defun my/merge-analysis-off ()
    "When the merge ends: its analysis goes."
    (dolist (buf (buffer-list))
      (when (eq (buffer-local-value 'my/merge-analysis-control buf) (current-buffer))
        (kill-buffer buf))))
  (add-hook 'ediff-cleanup-hook #'my/merge-analysis-off)

  ;; ---- ide-mode: a merge's colours and panes ----------------------------------
  ;; Ediff marks every difference you're not on in light gray, and the code's
  ;; own colours (light blue numbers...) vanish on it. Made for a dark theme:
  ;;   - a difference you're not on: a faint gray band, the code's colours kept
  ;;   - the one you're on: a dark tint of its pane's colour, code colours kept
  ;;   - inside it, the words that differ, the new stuff: white on green
  ;;     (in BASE they are the old stuff: on dark red)
  ;;   - in RESULT, git's conflict lines in their side's colour:
  ;;     <<<<<<< yours (blue)   ||||||| base (amber)   >>>>>>> theirs (purple)
  ;; In the control panel (the line at the bottom, where the merge's keys go):
  ;;   c  show / hide Claude, down the whole right side; it stays put while
  ;;      Ediff moves its panes. Drag its edge to resize, nearly shut to hide.
  ;;   C  Claude wide (60%) / back to 38%
  ;;   e  show / hide the explorer (the cursor stays in the control panel)
  ;;   L  the panes back as the merge started (`my/ide-reset-layout')
  ;;   i  show / hide the merge's analysis (see "a 3-way merge in a window of
  ;;      its own")
  ;; In the IDE window a merge starts with the explorer and Claude showing.
  ;; C-M-b, SPC a i w / e, and right-click on any mode line do the same
  ;; anywhere else.
  (defface my/merge-yours '((t :background "#4a9eff" :foreground "black"))
    "A merge's yours (A): its label, and its tint is `ediff-current-diff-A'.")
  (defface my/merge-theirs '((t :background "#b892f5" :foreground "black"))
    "A merge's theirs (B).")
  (defface my/merge-base '((t :background "#e0b050" :foreground "black"))
    "A merge's ancestor (BASE).")
  (defface my/merge-result '((t :background "#4fc1b0" :foreground "black"))
    "A merge's result.")
  (defface my/merge-marker-yours '((t :foreground "#6cb6ff" :weight bold))
    "<<<<<<< in the result.")
  (defface my/merge-marker-base '((t :foreground "#e0b050" :weight bold))
    "||||||| in the result.")
  (defface my/merge-marker-split '((t :foreground "#b0b0b0" :weight bold))
    "======= in the result.")
  (defface my/merge-marker-theirs '((t :foreground "#c9a8ff" :weight bold))
    ">>>>>>> in the result.")

  (defconst my/merge-marker-keywords
    '(("^<<<<<<<\\(?: .*\\)?$" 0 'my/merge-marker-yours t)
      ("^|||||||\\(?: .*\\)?$" 0 'my/merge-marker-base t)
      ("^=======$" 0 'my/merge-marker-split t)
      ("^>>>>>>>\\(?: .*\\)?$" 0 'my/merge-marker-theirs t))
    "Font-lock for git's conflict lines, in the merge's result.")

  (defconst my/merge-tints
    '(("A" . "#0f2a44") ("B" . "#2a1a40") ("C" . "#0d3330") ("Ancestor" . "#33290f"))
    "Background of the difference you're on, in each pane: a dark shade of
the pane's colour.")

  (defun my/merge-faces ()
    "Ediff's faces, readable on a dark theme. Only backgrounds, so the code
keeps its colours, except the changed words: white on green (BASE: dark red)."
    (dolist (tint my/merge-tints)
      (let ((side (car tint)))
        (set-face-attribute (intern (concat "ediff-current-diff-" side)) nil
                            :background (cdr tint) :foreground 'unspecified
                            :weight 'unspecified :inverse-video 'unspecified :extend t)
        (set-face-attribute (intern (concat "ediff-even-diff-" side)) nil
                            :background "#1b1e25" :foreground 'unspecified
                            :weight 'unspecified :inverse-video 'unspecified :extend t)
        (set-face-attribute (intern (concat "ediff-odd-diff-" side)) nil
                            :background "#23272f" :foreground 'unspecified
                            :weight 'unspecified :inverse-video 'unspecified :extend t)
        (set-face-attribute (intern (concat "ediff-fine-diff-" side)) nil
                            :background (if (equal side "Ancestor") "#6e2a2a" "#1f7a3a")
                            :foreground (if (equal side "Ancestor") "#ffe8e8" "#f0fff0")
                            :weight 'bold :inverse-video 'unspecified :extend nil))))
  (with-eval-after-load 'ediff-init (my/merge-faces))
  (add-hook 'spacemacs-post-theme-change-hook #'my/merge-faces)

  (defun my/merge-control-window ()
    "The control panel of a 3-way merge (Ediff) in this window, or nil."
    (cl-find-if (lambda (w)
                  (with-current-buffer (window-buffer w)
                    (and (eq major-mode 'ediff-mode)
                         (bound-and-true-p ediff-merge-job))))
                (window-list nil 'nomini)))

  (defun my/merge-clear-the-way ()
    "Before Ediff lays out its panes (it starts with `delete-other-windows'):
only side windows, the explorer and Claude on the right, may stay. A plain
window marked to stay (claude-code-ide marks every window it shows Claude
in) would be left in the middle of the merge, and Ediff can't start from
a side window."
    (dolist (w (window-list nil 'nomini))
      (unless (window-parameter w 'window-side)
        (set-window-parameter w 'no-delete-other-windows nil)))
    (when (window-parameter (selected-window) 'window-side)
      (when-let ((w (cl-find-if (lambda (w) (not (window-parameter w 'window-side)))
                                (window-list nil 'nomini))))
        (select-window w))))
  (add-hook 'ediff-before-setup-windows-hook #'my/merge-clear-the-way)

  (defun my/merge-explorer-toggle ()
    "Show or hide the explorer, staying in the merge's control panel."
    (interactive)
    (save-selected-window (my/ide-explorer-toggle)))

  (defun my/merge-keys ()
    "The panes' keys in Ediff's control panel. Ediff makes its keymap anew
for each session, then runs this."
    (define-key ediff-mode-map "c" #'my/ide-ai-toggle)
    (define-key ediff-mode-map "C" #'my/ide-ai-wider)
    (define-key ediff-mode-map "e" #'my/merge-explorer-toggle)
    (define-key ediff-mode-map "L" #'my/ide-reset-layout)
    (define-key ediff-mode-map "i" #'my/merge-analysis-toggle))
  (add-hook 'ediff-keymap-setup-hook #'my/merge-keys)

  (defun my/merge-brief-help ()
    "Ediff's one line of help, with the panes' keys."
    "? help  ·  i analysis  ·  c Claude  ·  C wider  ·  e explorer  ·  L layout")
  (with-eval-after-load 'ediff-help
    (setq-default ediff-brief-help-message-function #'my/merge-brief-help))

  ;; ---- ide-mode: a merge with the mouse ---------------------------------------
  ;; In RESULT a bar above each difference, as in VS Code, says which one it
  ;; is (▶ on the one you're on) and where it stands, with buttons:
  ;;   ✔ Accept incoming   their version (B) goes in
  ;;   ✘ Deny              yours (A) goes in instead
  ;;   ⧉ Both              yours, then theirs
  ;;   ↶ Undo              back to how the merge started there
  ;; Clicking another choice replaces the last one without asking; Undo
  ;; always goes back to the start. RESULT's top line has ◀ prev and next ▶.
  (defvar-local my/merge-buttons nil
    "In a merge's control buffer: the button bars in RESULT (overlays).")
  (defvar-local my/merge-choices nil
    "In a merge's control buffer: (N . CHOICE) for each difference a button
chose for: `yours', `incoming' or `both'.")

  (defface my/merge-bar '((t :background "#16191f" :foreground "#a9b4c6"))
    "The bar above each difference in a merge's result.")

  (defun my/merge-button (label face help command &optional header)
    "LABEL as a button in FACE that runs COMMAND (takes the click) on a click.
HEADER non-nil: the button is in a header line."
    (let ((map (make-sparse-keymap)))
      (define-key map (if header [header-line down-mouse-1] [down-mouse-1]) #'ignore)
      (define-key map (if header [header-line mouse-1] [mouse-1]) command)
      (propertize (format " %s " label)
                  'face face 'mouse-face 'highlight 'help-echo help
                  'keymap map 'pointer 'hand)))

  (defun my/merge-saved-p (n)
    "Non-nil if Ediff saved RESULT's own text of difference N (0-based)."
    (assoc (ediff-get-buffer 'C) (cdr (assoc n ediff-killed-diffs-alist))))

  (defun my/merge-choose (n choice)
    "In a merge's control buffer: settle difference N (0-based) with CHOICE,
`yours', `incoming', `both', or `undo' (the merge's own text back)."
    (ediff-jump-to-difference (1+ n))
    (let ((ediff-verbose-p nil))
      ;; RESULT's own text first: Ediff saves it once per difference, and a
      ;; second copy would ask before writing over it.
      (when (my/merge-saved-p n)
        (ediff-pop-diff n 'C))
      (setq my/merge-choices (assq-delete-all n my/merge-choices))
      (unless (eq choice 'undo)
        (pcase choice
          ('yours (ediff-copy-diff n 'A 'C))
          ('incoming (ediff-copy-diff n 'B 'C))
          ('both (ediff-copy-diff n nil 'C nil
                                  (concat (ediff-get-region-contents n 'A (current-buffer))
                                          (ediff-get-region-contents n 'B (current-buffer))))))
        (push (cons n choice) my/merge-choices)))
    (ediff-recenter)
    (my/merge-buttons-refresh))

  (defun my/merge-click (control fn)
    "A click on a merge's button: FN runs in CONTROL, the control buffer, with
its window selected (so its keys work next)."
    (when (buffer-live-p control)
      (let ((win (get-buffer-window control)))
        (when win (select-window win))
        (with-current-buffer control
          (funcall fn)))))

  (defun my/merge-status (n)
    "Where difference N (0-based) stands, in a few words."
    (pcase (alist-get n my/merge-choices)
      ('yours "you denied incoming: yours is in")
      ('incoming "you accepted incoming")
      ('both "you kept both")
      (_ (pcase (ediff-get-state-of-merge n)
           ("combined" "conflict: both sides changed this")
           ((or "default-A" "prefer-A") "only yours changed this: yours is in")
           ((or "default-B" "prefer-B") "only incoming changed this: incoming is in")
           (state (or state ""))))))

  (defun my/merge-bar (control n)
    "The two lines above difference N (0-based) in RESULT: where it stands,
then its buttons. Short, so they fit a narrow pane."
    (cl-flet ((act (choice)
                (lambda (_event)
                  (interactive "e")
                  (my/merge-click control (lambda () (my/merge-choose n choice))))))
      (concat
       (propertize (format " %s %d/%d · %s "
                           (if (eql n ediff-current-difference) "▶" " ")
                           (1+ n) ediff-number-of-differences (my/merge-status n))
                   'face 'my/merge-bar)
       "\n"
       (my/merge-button "✔ Accept incoming" 'my/merge-theirs
                        "Accept incoming: their version (B) goes in here" (act 'incoming))
       " "
       (my/merge-button "✘ Deny" 'my/merge-yours
                        "Deny incoming: yours (A) goes in here instead" (act 'yours))
       " "
       (my/merge-button "⧉ Both" 'my/merge-result
                        "Keep both: yours, then theirs" (act 'both))
       (when (alist-get n my/merge-choices)
         (concat " " (my/merge-button "↶ Undo" 'my/merge-base
                                      "Back to how the merge started here" (act 'undo))))
       "\n")))

  (defun my/merge-buttons-refresh ()
    "In a merge's control buffer: a bar of buttons above each difference in
RESULT. Runs after each command there, and after each button."
    (mapc #'delete-overlay my/merge-buttons)
    (setq my/merge-buttons nil)
    (when (and ediff-merge-job (buffer-live-p ediff-buffer-C))
      (let ((control (current-buffer)))
        (dotimes (n ediff-number-of-differences)
          (let* ((beg (ediff-get-diff-posn 'C 'beg n))
                 (ov (with-current-buffer ediff-buffer-C (make-overlay beg beg))))
            (overlay-put ov 'before-string (my/merge-bar control n))
            (push ov my/merge-buttons))))))

  (defun my/merge-nav (control)
    "◀ prev and next ▶, for RESULT's top line."
    (concat
     " "
     (my/merge-button "◀ prev" 'my/merge-bar "Previous difference"
                      (lambda (_event) (interactive "e")
                        (my/merge-click control (lambda ()
                                                  (ediff-previous-difference)
                                                  (my/merge-buttons-refresh))))
                      'header)
     " "
     (my/merge-button "next ▶" 'my/merge-bar "Next difference"
                      (lambda (_event) (interactive "e")
                        (my/merge-click control (lambda ()
                                                  (ediff-next-difference)
                                                  (my/merge-buttons-refresh))))
                      'header)
     " │"))

  (defun my/ide-merge-claude ()
    "Ask this project's Claude to resolve a conflicted file, and show it."
    (interactive)
    (let* ((root (my/ide-root))
           (file (my/ide-conflict-file root)))
      (my/ide-ai-show "claude")
      (let ((session (or (my/claude-session-in root)
                         (user-error "Claude is starting: try SPC a i M again in a moment"))))
        (claude-code-ide-send-prompt
         (format "Resolve the git merge conflicts in %s. Read both sides and the history (git log --merge -p) to keep what each side meant; explain each choice in one line. Don't stage or commit."
                 (file-relative-name file root))
         session))))

  ;; ---- ide-mode: images and OCR (SPC a i p, SPC a i o) ------------------------
  ;; SPC a i p  the picture on the clipboard (copy one, or Print Screen with
  ;;            Ctrl) goes to the AI pane: Claude gets the picture itself;
  ;;            Copilot and your server get its text, read by OCR. Nothing
  ;;            on the clipboard: drag over part of the screen to grab it.
  ;; SPC a i o  OCR only: the text of that picture onto the clipboard.
  ;; Pictures are kept in ~/.cache/ide-shots/. OCR needs tesseract:
  ;;   sudo apt install tesseract-ocr
  (defvar my/ide-shots-directory (expand-file-name "~/.cache/ide-shots/"))

  (defun my/ide-clipboard-image-p ()
    "Non-nil if the clipboard holds a PNG picture."
    (with-temp-buffer
      (and (eql 0 (call-process "xclip" nil t nil
                                "-selection" "clipboard" "-t" "TARGETS" "-o"))
           (progn (goto-char (point-min))
                  (re-search-forward "^image/png$" nil t)))))

  (defun my/ide-grab-image ()
    "Save the clipboard's picture, or a screen area you drag over, as a PNG.
Returns its file name."
    (make-directory my/ide-shots-directory t)
    (let ((file (expand-file-name (format-time-string "shot-%Y%m%d-%H%M%S.png")
                                  my/ide-shots-directory)))
      (if (my/ide-clipboard-image-p)
          (call-process "xclip" nil (list :file file) nil
                        "-selection" "clipboard" "-t" "image/png" "-o")
        (message "Drag over the part of the screen to grab (Esc cancels)")
        (call-process "gnome-screenshot" nil nil nil "-a" "-f" file))
      (unless (and (file-exists-p file)
                   (> (file-attribute-size (file-attributes file)) 0))
        (ignore-errors (delete-file file))
        (user-error "No picture: nothing on the clipboard, and no area grabbed"))
      file))

  (defun my/ide-ocr (file)
    "The text in picture FILE, read by tesseract."
    (unless (executable-find "tesseract")
      (user-error "OCR needs tesseract: sudo apt install tesseract-ocr"))
    (with-temp-buffer
      (unless (eql 0 (call-process "tesseract" nil (list t nil) nil file "-"))
        (user-error "tesseract couldn't read %s" (abbreviate-file-name file)))
      (string-trim (buffer-string))))

  (defun my/ide-paste-image ()
    "Send a picture to the AI pane (see the notes above)."
    (interactive)
    (let* ((file (my/ide-grab-image))
           (server (or (frame-parameter nil 'my/ide-ai) "claude")))
      (my/ide-ai-show server)
      (let ((buf (window-buffer (my/ide-ai-window))))
        (pcase server
          ;; Claude reads the picture from its path: it shows as [Image #n].
          ("claude" (with-current-buffer buf
                      (eat-term-send-string eat-terminal (concat file " "))))
          ("copilot" (with-current-buffer buf
                       (eat-term-send-string eat-terminal (my/ide-ocr file))))
          (_ (with-current-buffer buf
               (goto-char (point-max))
               (insert (my/ide-ocr file)))))
        (message "Added %s to %s" (abbreviate-file-name file) server))))

  (defun my/ide-ocr-to-clipboard ()
    "OCR a picture (clipboard, or a screen area) and copy its text."
    (interactive)
    (let ((text (my/ide-ocr (my/ide-grab-image))))
      (if (string-empty-p text)
          (message "No text found in the picture")
        (kill-new text)
        (message "Copied %d characters: %s" (length text)
                 (truncate-string-to-width (car (split-string text "\n")) 50 nil nil "…")))))

  (spacemacs/set-leader-keys
    "aib" #'my/ide-compile
    "air" #'my/ide-run
    "aid" #'my/ide-debug
    "aiD" #'my/ide-ccs-window
    "aim" #'my/ide-merge
    "aiM" #'my/ide-merge-claude
    "aip" #'my/ide-paste-image
    "aio" #'my/ide-ocr-to-clipboard)

  ;; ---- Every new window gets the layout, behind a cutscene ---------------
  ;; Each new Emacs window with nothing to open (the GUI at startup, and
  ;; every `emacsclient -c', the second one included) gets the layout.
  ;; A cutscene covers the window from the moment it appears: the pet, as
  ;; Gojo, waits under the stars while the layout is built, then fires
  ;; Hollow Purple (quirky/gojo-splash.el), and the blast clears onto the
  ;; finished layout. The GUI's cover starts in `dotspacemacs/user-init'.
  ;; Windows opened on a file (`emacsclient -c FILE') are left alone.
  (defun my/layout-frame-p (frame)
    "Non-nil if FRAME should get the layout: a graphical window not laid
out yet, with one window showing the home screen (or *scratch*)."
    (and (frame-live-p frame)
         (display-graphic-p frame)
         (not (frame-parent frame))
         (not (frame-parameter frame 'my/laid-out))
         (= 1 (length (window-list frame 'nomini)))
         (member (buffer-name (window-buffer (frame-root-window frame)))
                 (list (bound-and-true-p spacemacs-buffer-name) "*scratch*"))))

  (defun my/layout-frame (frame)
    "Cover FRAME with the cutscene, held until the layout is built underneath.
A FRAME that gets no layout loses its cover, if it has one."
    (if (not (my/layout-frame-p frame))
        (when (fboundp 'gojo-splash-stop)
          (gojo-splash-stop frame))
      (set-frame-parameter frame 'my/laid-out t)
      (set-frame-parameter frame 'fullscreen 'maximized)
      ;; The GUI's window is covered already (since `dotspacemacs/user-init').
      (when (fboundp 'gojo-splash-start)
        (gojo-splash-start frame nil 'hold))
      ;; A moment later, so the cutscene is on screen before the build
      ;; holds up redrawing for a second.
      (run-with-timer 0.3 nil #'my/layout-frame-build frame)))

  (defun my/layout-frame-build (frame)
    "Build the layout in FRAME, then let the cutscene play on to reveal it.
The first window after a quit with SPC q q opens in ~ (`my/fresh-pick'),
the others in the project."
    (when (frame-live-p frame)
      (unwind-protect
          (let ((fresh (my/take-fresh-start-note)))
            (with-selected-frame frame
              (select-window (frame-root-window frame))
              (condition-case err
                  (my/ide-layout (if fresh (my/fresh-pick) (my/startup-pick-now)))
                (error (message "The layout didn't open: %s"
                                (error-message-string err))))))
        (when (fboundp 'gojo-splash-release)
          (gojo-splash-release frame)))))

  (defun my/startup-layout ()
    "Lay out the window Emacs started with (not for a daemon: its windows
come from emacsclient, see `my/layout-client-frame')."
    (unless (daemonp)
      (my/layout-frame (selected-frame))))
  ;; Wait until startup is over and the home buffer is showing.
  (run-with-idle-timer 0.5 nil #'my/startup-layout)

  ;; emacsclient: the new window's hook runs before anything is drawn, so the
  ;; cutscene is the first thing you see. Whether files were given is only
  ;; known inside `server-execute', so it is noted there.
  (defvar my/client-files nil
    "While emacsclient's request runs: non-nil if it named files to open.")
  (defun my/note-client-files (fn proc files &rest args)
    (let ((my/client-files files))
      (apply fn proc files args)))
  (advice-add 'server-execute :around #'my/note-client-files)
  (defun my/layout-client-frame ()
    "A new emacsclient window: lay it out, unless it opens files."
    (unless my/client-files
      (my/layout-frame (selected-frame))))
  (add-hook 'server-after-make-frame-hook #'my/layout-client-frame)

  ;; ---- SPC q r brings Claude back ----------------------------------------
  ;; Just before a restart (SPC q r), note every Claude running in an Emacs
  ;; terminal: its folder and its conversation id, which Claude writes to
  ;; ~/.claude/sessions/<pid>.json. After the restart each one is started
  ;; again with --resume <id>, so you land back in the same conversations.
  ;; A plain quit (SPC q q) saves nothing; a note older than 5 minutes
  ;; (restart cancelled) is thrown away.
  (defvar my/claude-restart-file
    (expand-file-name "claude-restart-sessions.eld" spacemacs-cache-directory))

  (defun my/claude-live-sessions ()
    "List of (DIRECTORY SESSION-ID), one per Claude running in an Emacs terminal."
    (delq nil
          (mapcar
           (lambda (proc)
             (let ((buf (process-buffer proc))
                   (file (format "~/.claude/sessions/%s.json" (process-id proc))))
               (when (and (process-live-p proc) (buffer-live-p buf)
                          (with-current-buffer buf (derived-mode-p 'eat-mode))
                          (file-readable-p file))
                 (let ((info (with-temp-buffer
                               (insert-file-contents file)
                               (ignore-errors (json-parse-buffer :object-type 'alist)))))
                   (when (and (alist-get 'cwd info) (alist-get 'sessionId info))
                     (list (alist-get 'cwd info) (alist-get 'sessionId info)))))))
           (process-list))))

  (defun my/claude-save-for-restart (&rest _)
    (let ((sessions (my/claude-live-sessions)))
      (if sessions
          (with-temp-file my/claude-restart-file (prin1 sessions (current-buffer)))
        (ignore-errors (delete-file my/claude-restart-file)))))
  (advice-add 'restart-emacs :before #'my/claude-save-for-restart)

  (defun my/claude-read-restart-file ()
    "Sessions saved by the last restart, or nil. Deletes the file either way."
    (when (file-readable-p my/claude-restart-file)
      (let ((age (float-time
                  (time-since (file-attribute-modification-time
                               (file-attributes my/claude-restart-file)))))
            (sessions (ignore-errors
                        (with-temp-buffer
                          (insert-file-contents my/claude-restart-file)
                          (read (current-buffer))))))
        (delete-file my/claude-restart-file)
        (when (< age 300) sessions))))

  (defun my/claude-resume-after-restart ()
    "Bring back the saved Claudes in side windows (when the startup layout,
which does this itself, didn't run)."
    (dolist (s (my/claude-read-restart-file))
      (my/claude-start (car s) (cadr s) 'side)))
  ;; After the startup layout (0.5 s) has put its windows in place.
  (run-with-idle-timer 2 nil #'my/claude-resume-after-restart)

  ;; Right-click in ordinary buffers opens a menu with Cut / Copy / Paste.
  (context-menu-mode 1)

  ;; ---- Clipboard history file -------------------------------------------
  ;; Everything you copy in Emacs (y, M-w, ...) and anything copied in other
  ;; apps that you paste into Emacs is appended to ~/clipboard-history.txt
  ;; (private, mode 600). Deletions (x, dd, cw...) are not logged, and
  ;; anything that looks like an API key / token / private key is skipped.
  (setq save-interprogram-paste-before-kill t
        kill-ring-max 500)
  (defvar my/clip-log-file (expand-file-name "~/clipboard-history.txt"))
  (defvar my/clip-secret-regexp
    (concat "sk-[A-Za-z0-9_-]\\{16,\\}"            ; Anthropic / OpenAI
            "\\|gh[pousr]_[A-Za-z0-9]\\{20,\\}"    ; GitHub
            "\\|github_pat_"
            "\\|AKIA[0-9A-Z]\\{16\\}"              ; AWS
            "\\|AIza[0-9A-Za-z_-]\\{30,\\}"        ; Google
            "\\|xox[abprs]-"                       ; Slack
            "\\|-----BEGIN [A-Z ]*PRIVATE KEY"))
  (defvar my/clip-last-logged nil)
  (defun my/clip-log (string &rest _)
    (let ((cmd (and (symbolp this-command) this-command)))
      (when (and (stringp string)
                 (> (length (string-trim string)) 1)
                 (< (length string) 200000)
                 (not (equal string my/clip-last-logged))
                 (not (string-match-p my/clip-secret-regexp string))
                 (not (and cmd (string-match-p
                                "delete\\|change\\|substitute\\|backward-kill\\|\\`kill-\\(line\\|word\\|region\\|whole\\|sexp\\)"
                                (symbol-name cmd)))))
        (setq my/clip-last-logged string)
        (ignore-errors
          (with-file-modes #o600
            (write-region
             (format "----- %s  %s -----\n%s\n\n"
                     (format-time-string "%Y-%m-%d %H:%M:%S")
                     (or cmd "?")   ; which command copied it
                     (substring-no-properties string))
             nil my/clip-log-file 'append 'silent))))))
  (advice-add 'kill-new :after #'my/clip-log)

  (spacemacs/set-leader-keys
    "acc" #'claude-code-ide
    "act" #'claude-code-ide-toggle
    "acp" #'claude-code-ide-send-prompt
    "aca" #'claude-code-ide-insert-at-mentioned
    "acr" #'claude-code-ide-resume
    "acm" #'claude-code-ide-menu
    "acg" #'gptel)

  ;; ---- qutebrowser (home/.config/qutebrowser/config.py) ------------------
  ;; Web links opened from Emacs (an Org link, RET on a URL, & in eww) open
  ;; in qutebrowser, the browser driven with vim keys, when it's installed.
  (when (executable-find "qutebrowser")
    (setq browse-url-browser-function #'browse-url-generic
          browse-url-secondary-browser-function #'browse-url-generic
          browse-url-generic-program "qutebrowser"))
  ;; SPC a Q opens qutebrowser in its own window: on the web address under
  ;; the cursor if there is one, else its start page (a new tab when it's
  ;; already open). It runs on its own, so it stays open through SPC q r.
  ;; (SPC a q is the browser inside Emacs, below.)
  (defun my/qutebrowser ()
    "Open qutebrowser, on the web address under the cursor if there is one."
    (interactive)
    (if (not (executable-find "qutebrowser"))
        (message "qutebrowser isn't installed: sudo apt install qutebrowser")
      (let ((url (thing-at-point 'url t)))
        (apply #'call-process "qutebrowser" nil 0 nil (and url (list url)))
        (message "qutebrowser: %s" (or url "start page")))))
  (spacemacs/set-leader-keys "aQ" #'my/qutebrowser)

  ;; ---- Web browser inside Emacs: EAF ------------------------------------
  ;; SPC a q opens a web page in the window you're in, as an Emacs buffer
  ;; (it's in SPC b b, closes with SPC b d / x). It's EAF's browser
  ;; (github.com/emacs-eaf): Chrome's engine through Qt, so pages look and
  ;; work as in Chrome. On the address under the cursor if there is one,
  ;; else it asks: an address, words to search, or one from your history.
  ;; EAF lives in ~/.emacs.d/site-lisp/emacs-application-framework (setup.py
  ;; puts it there); its Qt parts come from apt (python3-pyqt6.qtwebengine...).
  ;; In the page (keys go to the page; Spacemacs's leader is M-m there):
  ;;   f / F    letters on every link: type them to follow it / in a new buffer
  ;;   j k / d u  scroll a line / half a page;  H L  back / forward
  ;;   o        open another address;  r reload;  x close
  ;;   click or i in a text box to type; Esc leaves the box
  (defconst my/eaf-dir
    (expand-file-name "site-lisp/emacs-application-framework" user-emacs-directory))
  (when (file-directory-p my/eaf-dir)
    (add-to-list 'load-path my/eaf-dir)
    (add-to-list 'load-path (expand-file-name "app/browser" my/eaf-dir))
    (autoload 'eaf-open-browser "eaf-browser" nil t)
    (autoload 'eaf-open-browser-with-history "eaf-browser" nil t))

  (defvar my/eaf-python-ok nil "Non-nil once EAF's Python side was found to import.")

  (defun my/eaf-python-ok-p ()
    "Non-nil if python3 has the Qt and EAF modules EAF's browser needs."
    (or my/eaf-python-ok
        (setq my/eaf-python-ok
              (zerop (call-process "python3" nil nil nil "-c"
                                   "import PyQt6.QtWebEngineWidgets, epc, sexpdata, tld")))))

  (defun my/browser ()
    "Open a web page here, in this window (EAF's browser): the address under
the cursor, else one you type (words search the web)."
    (interactive)
    (let ((url (thing-at-point 'url t)))
      (cond
       ((not (locate-library "eaf-browser"))
        (message "EAF isn't installed: run setup/setup.py (step eaf)"))
       ((not (my/eaf-python-ok-p))
        (message "EAF needs: sudo apt install python3-pyqt6.qtwebengine python3-epc python3-sexpdata python3-tld python3-socks libxcb-cursor0 aria2"))
       (t
        ;; eaf-browser.el uses eaf.el's functions but doesn't load it:
        ;; eaf first, or the autoload fails (void eaf-get-theme-...-color).
        (require 'eaf)
        (require 'eaf-browser)
        (if url
            (eaf-open-browser url)
          (call-interactively #'eaf-open-browser-with-history))))))
  (spacemacs/set-leader-keys "aq" #'my/browser)

  ;; Evil would take the page's keys (f, j, k...) for itself: EAF buffers
  ;; start in Emacs state, so the keys go to the page. (EAF's own
  ;; eaf-evil.el instead switches evil off in every buffer.)
  (with-eval-after-load 'eaf
    (evil-set-initial-state 'eaf-mode 'emacs))
  (with-eval-after-load 'eaf-browser
    (setq eaf-browser-default-search-engine "google"
          eaf-browser-dark-mode "follow")   ; dark pages with a dark Emacs theme
    ;; Esc leaves a text box, so the keys above work again.
    (eaf-bind-key clear_focus "<escape>" eaf-browser-keybinding))
  ;; The other way: Ctrl-e in a text box on a page (also ,e for the URL and
  ;; ,s for the page source) opens the text here, in its own window, as
  ;; /tmp/qutebrowser-editor-XXXX. That window skips the layout and the
  ;; cutscene (it opens a file). A line on top says how to send it back.
  (add-to-list 'auto-mode-alist '("/qutebrowser-editor-[^/]*\\'" . text-mode))
  (defun my/qutebrowser-edit-setup ()
    "In text from qutebrowser: a line on top says how to send it back."
    (when (and buffer-file-name
               (string-match-p "/qutebrowser-editor-" buffer-file-name))
      (setq-local header-line-format
                  "  From qutebrowser:   :w  updates the page   :wq  sends it and closes   :q!  closes, unsent")))
  (add-hook 'text-mode-hook #'my/qutebrowser-edit-setup)

  ;; ---- Claude chat window (gptel) ---------------------------------------
  ;; SPC a c g (or SPC $ g g) opens a chat buffer; type, then C-c RET to send.
  ;; Needs an Anthropic API key, read from $ANTHROPIC_API_KEY or ~/.authinfo:
  ;;   machine api.anthropic.com login apikey password sk-ant-...
  (with-eval-after-load 'gptel
    (setq gptel-model 'claude-sonnet-5-5
          gptel-backend
          (gptel-make-anthropic "Claude"
            :stream t
            :models '(claude-sonnet-5-5 claude-opus-5-5 claude-haiku-5-5)
            :key (lambda ()
                   (or (getenv "ANTHROPIC_API_KEY")
                       (gptel-api-key-from-auth-source "api.anthropic.com"))))))
  )


;; Do not write anything past this comment. This is where Emacs will
;; auto-generate custom variable definitions.
