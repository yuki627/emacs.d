;;;  This isA my personal Emacs configuration  -*- lexical-binding: t; -*-
;;; Code:


(require 'package)
(add-to-list 'package-archives '("gnu"   . "https://elpa.gnu.org/packages/"))
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(add-to-list 'package-archives '("org" . "https://orgmode.org/elpa/"))
(package-initialize)

  (unless (package-installed-p 'leaf)
    (package-refresh-contents)
    (package-install 'leaf))

;;; GccEmacs (native-comp) stuff
(when (and (fboundp 'native-comp-available-p) (native-comp-available-p))
  (progn
    (setq native-comp-async-report-warnings-errors nil)
    (setq native-comp-deferred-compilation t)
    (add-to-list 'native-comp-eln-load-path (expand-file-name "eln-cache/" user-emacs-directory))
    (setq package-native-compile t)))

;; Fix for undefined set-local function in vertico and corfu
(defun set-local (var val)
  "Set buffer-local variable VAR to VAL."
  (set-variable var val t))

(leaf leaf-keywords
  :ensure t
  :init
  ;; optional packages if you want to use :hydra, :el-get, :blackout,,,
  (leaf hydra :ensure t)
  (leaf el-get :ensure t)
  (leaf blackout :ensure t)
  (leaf use-package :ensure t)
  (leaf diminish :ensure t)
  (leaf delight :ensure t)
  :config
  ;; initialize leaf-keywords.el
  (leaf-keywords-init))

(leaf leaf-tree :ensure t)
(leaf leaf-convert :ensure t)

(leaf exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns x))
  :custom
  ((exec-path-from-shell-arguments . nil)
   (exec-path-from-shell-check-startup-files . nil)
   (exec-path-from-shell-variables . '("PATH" "MANPATH")))
  :config
  (exec-path-from-shell-initialize))


(leaf mac-path
  :ensure nil
  :config
  (add-to-list 'exec-path "/opt/homebrew/bin")
  (add-to-list 'exec-path "/opt/homebrew/share/flutter/bin")
  (setenv "PATH"
          (concat "/opt/homebrew/bin:"
                  "/opt/homebrew/share/flutter/bin:"
                  (getenv "PATH"))))

(leaf leaf
  :config
  (leaf leaf-convert :ensure t)
  (leaf leaf-tree
    :ensure t
    :custom ((imenu-list-size . 30)
             (imenu-list-position . 'left))))

(leaf macrostep
  :ensure t
  :bind (("C-c e" . macrostep-expand)))


(leaf evil
  :doc "Extensible Vi layer for Emacs."
  :tag "emulations" "emacs>=24.1"
  :url "https://github.com/emacs-evil/evil"
  :ensure t
  :diminish undo-tree-mode
  :init
  (setq evil-want-C-u-scroll  t
        evil-want-keybinding  nil
        evil-normal-state-cursor 'box
        evil-insert-state-cursor 'bar
        evil-visual-state-cursor 'box
        evil-motion-state-cursor 'box
        evil-replace-state-cursor 'hbar)
  ;; :bind (("C-z" . evil-mode))
  :hook (after-init-hook . evil-mode)
  :preface
  (defun ian/save-and-kill-this-buffer ()
    (interactive)
    (save-buffer)
    (kill-this-buffer))
  :config
  (with-eval-after-load 'evil-maps ; avoid conflict with company tooltip selection
    (define-key evil-insert-state-map (kbd "C-n") nil)
    (define-key evil-insert-state-map (kbd "C-p") nil)
    (define-key evil-motion-state-map (kbd "SPC") nil)
    (define-key evil-motion-state-map (kbd "RET") nil)
    (define-key evil-motion-state-map (kbd "TAB") nil)
    (define-key evil-motion-state-map (kbd "C-o") nil)
    (define-key evil-insert-state-map (kbd "C-k") nil)
    (define-key evil-motion-state-map (kbd "C-y") nil)
    (define-key evil-insert-state-map (kbd "C-y") nil)
    (define-key evil-insert-state-map (kbd "C-v") 'evil-normal-state)
    (define-key evil-normal-state-map (kbd "C-v") 'evil-normal-state)
    (define-key evil-normal-state-map (kbd "C-q") 'evil-normal-state)
    (define-key evil-insert-state-map (kbd "C-q") 'evil-normal-state)
    (define-key evil-normal-state-map (kbd "M-c") 'evil-normal-state)
    (define-key evil-insert-state-map (kbd "M-c") 'evil-normal-state)
    (define-key evil-insert-state-map (kbd "C-a") 'mwim-beginning-of-code-or-line)
    (define-key evil-normal-state-map (kbd "C-a") 'mwim-beginning-of-code-or-line)
    (define-key evil-insert-state-map (kbd "C-e") 'mwim-end-of-code-or-line)
    (define-key evil-normal-state-map (kbd "C-e") 'mwim-end-of-code-or-line)
    (define-key evil-visual-state-map (kbd "C-a") 'mwim-beginning-of-code-or-line)
    (define-key evil-visual-state-map (kbd "C-e") 'mwim-end-of-code-or-line)
    (define-key evil-insert-state-map (kbd "C-r") 'evil-search-backward)
    (define-key evil-normal-state-map (kbd "C-r") 'evil-search-backward)
  (evil-ex-define-cmd "q" #'kill-this-buffer)
  (evil-ex-define-cmd "qq" #'kill-this-buffer)
  (evil-ex-define-cmd "wq" #'ian/save-and-kill-this-buffer)))



(leaf evil-collection
  :doc "A set of keybindings for Evil mode"
  :url "https://github.com/emacs-evil/evil-collection"
  :ensure t
  :after evil
  :config
  (setq evil-collection-company-use-tng nil)
  (evil-collection-init))

(leaf evil-commentary
  :doc "Comment stuff out. A port of vim-commentary."
  :tag "evil-commentary" "commentary" "comment" "evil"
  :url "http://github.com/linktohack/evil-commentary"
  :ensure t
  :after evil
  :diminish
  :config (evil-commentary-mode +1))

(leaf evil-surround
  :doc "emulate surround.vim from Vim"
  :req "evil-1.2.12"
  :tag "evil" "vi" "emulation"
  :added "2024-01-16"
  :ensure t
  :after evil
  :config
  (global-evil-surround-mode 1))

(leaf evil-terminal-cursor-changer
  :doc "Change cursor shape and color by evil state in terminal"
  :tag "cursor" "terminal" "evil"
  :url "https://github.com/7696122/evil-terminal-cursor-changer"
  :added "2024-01-16"
  :ensure t
  :config
    (unless (display-graphic-p)
          (require 'evil-terminal-cursor-changer)
          (evil-terminal-cursor-changer-activate)))

;; -----------------------------------------------------------------------------------------
;;
;; Generic Configurations
;;
;; -----------------------------------------------------------------------------------------

(leaf mozc
  :doc "Minor mode to input Japanese with Mozc"
  :req "emacs-24.3"
  :tag "input method" "multilingual" "mule" "emacs>=24.3"
  :url "https://github.com/google/mozc"
  :added "2025-01-25"
  :emacs>= 24.3
  :ensure t
  :require t
  :custom
  (mozc-candidate-style . 'overlay)
  :config
  (set-language-environment "Japanese")
  (setq default-input-method "japanese-mozc")
  (prefer-coding-system 'utf-8))



;; Silencer
(leaf no-littering
  :doc "Keep .emacs.d clean"
  :url "https://github.com/emacscollective/no-littering"
  :ensure t
  :require t)

(leaf *encoding
  :doc "It's time to use UTF-8"
  :config
  (set-locale-environment "en_US.UTF-8")
  (prefer-coding-system          'utf-8-unix)
  (set-default-coding-systems    'utf-8-unix)
  (set-selection-coding-system   'utf-8-unix)
  (set-buffer-file-coding-system 'utf-8-unix))

(leaf *formatting
  :custom
  (truncate-lines        . t)
  (require-final-newline . t)
  (tab-width             . 2)
  (indent-tabs-mode      . nil))

(leaf autorevert
  :ensure nil
  :global-minor-mode global-auto-revert-mode
  :custom
  ((auto-revert-interval . 1)
   (auto-revert-verbose . nil)
   (global-auto-revert-non-file-buffers . t)
   (auto-revert-check-vc-info . t))
  :config
  (add-hook
   'focus-in-hook
   #'auto-revert-buffers))

(leaf *recovery
  :doc "Save place of cursor"
  :global-minor-mode save-place-mode)

(leaf *tramp
  :doc "Edit remote file via SSH or SCP"
  :custom
  (tramp-auto-save-directory . "~/.emacs.d/.cache/tramp/")
  (tramp-chunksize           . 2048))

(leaf *large-file
  :doc "Adjust large file threshold"
  :custom
  (large-file-warning-threshold . 1000000))

;; NOTE: Required to enable Accessibility in Security Settings panel at first time.
;; If it does not work, try removing and adding Emacs to Accessibility again.
;; After reinstall or upgrade Emacs, remove and add app again in the accessibility panel.
;; https://stackoverflow.com/questions/54973241/applescript-application-is-not-allowed-to-send-keystrokes
;; (leaf always-eisuu-on-emacs
;;   :config
;;   (when (eq system-type 'darwin)
;;     (add-function
;;      :after after-focus-change-function
;;      (lambda ()
;;        (if (frame-focus-state)
;;            (progn
;;              (do-applescript "tell application \"System Events\" to key code 102"))))))) ; send eisuu

(leaf gcmh
  :doc "release gc"
  :ensure t
  :blackout t
  :custom (gcmh-mode . t)
  (gcmh-verbose . t)     
  (gcmh-idle-delay . 120)
  (gcmh-high-cons-threshold . #x80000000)
  (garbage-collection-messages . t)
  :config
  (gcmh-mode 1))

(leaf mwim
  :doc "Switch between the beginning/end of line or code"
  :ensure t
  :bind (("C-a" . mwim-beginning-of-code-or-line)
         ("C-e" . mwim-end-of-code-or-line)))

(leaf auto-package-update
  :doc "Automatically update Emacs packages."
  :url "http://github.com/rranelli/auto-package-update.el"
  :ensure t
  :config
  (setq auto-package-update-delete-old-versions t)
  (setq auto-package-update-hide-results t)
  (auto-package-update-maybe))

(leaf emacs
  :doc "the extensible text editor"
  :tag "builtin"
  :added "2023-12-23"
  :config
  (setq ring-bell-function 'ignore       ; minimize distraction
        frame-resize-pixelwise t
        default-directory "~/")
  (tool-bar-mode -1)
  (menu-bar-mode -1)
  (xterm-mouse-mode 1)
  (setq make-backup-files nil)
  (setq auto-save-default nil)
  (setq select-enable-clipboard t)
  (defalias 'yes-or-no-p 'y-or-n-p)
  (display-time-mode t)
  (column-number-mode t)
  (blink-cursor-mode 0)
  ;; better scrolling experience
  (setq scroll-margin 0
        scroll-conservatively 101 ; > 100
        scroll-preserve-screen-position t
        auto-window-vscroll nil)
  ;; Always use spaces for indentation
  (setq-default indent-tabs-mode nil)
  (setq command-line-default-directory "~/")
  ;; Omit default startup screen
  (setq inhibit-startup-screen t))

(defun my/eshell-toggle ()
  (interactive)
  (let ((buf (get-buffer "*eshell*")))
    (if (and buf (get-buffer-window buf))
        ;; すでに表示されていたら閉じる
        (delete-window (get-buffer-window buf))
      ;; なければ下に表示
      (progn
        (split-window-vertically -15) ;; 高さ15行で下に出す
        (other-window 1)
        (eshell)))))


(leaf emacs
  :doc "the extensible text editor"
  :tag "builtin"
  :added "2023-12-23"
  :preface
  (defun ian/split-and-follow-horizontally ()
    "Split window below."
    (interactive)
    (split-window-below)
    (other-window 1))
  (defun ian/split-and-follow-vertically ()
    "Split window right."
    (interactive)
    (split-window-right)
    (other-window 1))
  :config
  (global-set-key (kbd "C-x 2") #'ian/split-and-follow-horizontally)
  (global-set-key (kbd "C-x 3") #'ian/split-and-follow-vertically)
  (global-set-key (kbd  "C-c @") 'set-mark-command)
  ;;(global-set-key (kbd  "M-o") 'backward-word)
  ;;(global-set-key (kbd  "C-o") 'backward-char)
  (global-set-key (kbd "C-/") 'undo)
  (define-key key-translation-map (kbd "C-h") (kbd "<DEL>"))
  (define-key global-map [?¥] [?\\]))


(leaf magit
  :doc "A Git porcelain inside Emacs."
  :req "emacs-25.1" "compat-29.1.4.4" "dash-20221013" "git-commit-20231030" "magit-section-20231202" "seq-2.24" "transient-20231204" "with-editor-20230917"
  :url "https://github.com/magit/magit"
  :ensure t
  :bind ("C-x g" . magit-status))

;; ;; (leaf modus-themes
;; ;;   :ensure t
;; ;;   :config
;; ;;     ;; Add all your customizations prior to loading the themes
;; ;;   (setq modus-themes-italic-constructs t
;; ;;         modus-themes-bold-constructs t
;; ;;         modus-themes-mixed-fonts nil
;; ;;         modus-themes-variable-pitch-ui t
;; ;;         modus-themes-custom-auto-reload t
;; ;;         modus-themes-disable-other-themes t

;; ;;         ;; Options for `modus-themes-prompts' are either nil (the
;; ;;         ;; default), or a list of properties that may include any of those
;; ;;         ;; symbols: `italic', `WEIGHT'
;; ;;         modus-themes-prompts '(italic bold)
;; ;;         )
;; ;;  (load-theme 'modus-vivendi-tinted :no-confirm)
;; ;;  (define-key global-map (kbd "<f5>") #'modus-themes-toggle))


;; (leaf doom-themes
;;   :ensure t
;;   :config
;;   (load-theme 'doom-gruvbox t)

;;   (dolist (face '(default
;;                   fringe
;;                   mode-line
;;                   mode-line-inactive
;;                   line-number
;;                   line-number-current-line))
;;     (set-face-background face "#000000")))


;; (leaf ef-themes
;;   :ensure t
;;   :bind
;;   (("<f5>" . ef-themes-select)
;;    ("C-<f5>" . ef-themes-select-dark)
;;    ("M-<f5>" . ef-themes-select-light))
;;   :config
;;   (load-theme 'ef-elea-dark t))


(leaf kusanagi-theme
  :vc (:url "https://github.com/LionyxML/kusanagi-theme"
       :rev :newest)
  :config
  (add-to-list 'custom-theme-load-path
               (file-name-directory
                (locate-library "kusanagi-theme")))
  (load-theme 'kusanagi t))

(leaf doom-modeline
 :doc "A minimal and modern mode-line"
 :req "emacs-25.1" "compat-29.1.4.2" "nerd-icons-0.1.0" "shrink-path-0.3.1"
 :tag "mode-line" "faces" "emacs>=25.1"
 :url "https://github.com/seagle0128/doom-modeline"
 :added "2024-01-14"
 :emacs>= 25.1
 :ensure t
 :after nerd-icons
 :init (doom-modeline-mode 1))


(leaf display-line-numbers
  :disabled
  :doc "interface for display-line-numbers"
  :config
  (global-display-line-numbers-mode))


(leaf clipetty
  :doc "Send every kill from a TTY frame to the system clipboard."
  :req "emacs-25.1"
  :tag "convenience" "terminals" "emacs>=25.1"
  :url "https://github.com/spudlyo/clipetty"
  :added "2025-01-12"
  :emacs>= 25.1
  :ensure t
  :config
  (global-clipetty-mode)
  (setq x-select-enable-clipboard t))


(leaf xclip
  :doc "Copy&paste GUI clipboard from text terminal OS側にもxclipをインストールする必要あり"
  :tag "tools" "convenience"
  :url "https://elpa.gnu.org/packages/xclip.html"
  :added "2025-01-13"
  :ensure t
  :config
  (xclip-mode 1))

(leaf vterm
  :doc "Emacs libvterm integration"
  :url "https://github.com/akermu/emacs-libvterm"
  :ensure t
  :custom
  (cursor-type               . 'bar)
  (vterm-ignore-blink-cursor . t)
  :bind
  (:vterm-mode-map
   ("C-c C-l"    . vterm-clear)
   ("C-o"        . previous-window-any-frame))
  :custom-face
  (vterm-color-red     . '((t (:foreground "#ff79c6" :background "#ff9ad4"))))
  (vterm-color-magenta . '((t (:foreground "#bd93f9" :background "#a9a1e1")))))


(leaf dashboard
  :ensure t
  :setq
  ((dashboard-startup-banner . "")
   (dashboard-center-content . t)
   (dashboard-set-heading-icons . t)
   (dashboard-set-file-icons . t)
   (dashboard-projects-backend . 'projectile)
   (dashboard-set-navigator . t)
   (dashboard-items . '((agenda . 7)
                        (recents . 5)
                        (bookmarks . 5)
                        (projects . 5)))
   (dashboard-footer-messages . '("")))
  :config
  (dashboard-setup-startup-hook))


(leaf delsel
  :doc "delete selection if you insert"
  :tag "builtin"
  :added "2023-12-23"
  :config (delete-selection-mode +1))

(leaf scroll-bar
  :doc "window system-independent scroll bar support"
  :tag "builtin" "hardware"
  :added "2023-12-23"
  :config (scroll-bar-mode -1))

(leaf simple
  :doc "basic editing commands for Emacs"
  :tag "builtin" "internal"
  :added "2023-12-23"
  :config (column-number-mode +1))

(leaf files
  :doc "file input and output commands for Emacs"
  :tag "builtin"
  :added "2023-12-23"
  :config
  (setq confirm-kill-processes nil
        create-lockfiles nil ; don't create .# files (crashes 'npm start')
        make-backup-files nil))


(leaf autorevert
  :doc "revert buffers when files on disk change"
  :tag "builtin"
  :added "2023-12-23"
  :config
  (global-auto-revert-mode +1)
  (setq auto-revert-interval 2
        auto-revert-check-vc-info t
        global-auto-revert-non-file-buffers t
        auto-revert-verbose nil))

(leaf mwheel
  :doc "Mouse wheel support"
  :tag "builtin" "mouse"
  :added "2023-12-23"
  :ensure nil
  :config (setq mouse-wheel-scroll-amount '(2 ((shift) . 1))
                mouse-wheel-progressive-speed nil))


(leaf paren
  :doc "highlight matching paren"
  :tag "builtin"
  :added "2023-12-23"
  :ensure nil
  :init (setq show-paren-delay 0)
  :config (show-paren-mode +1))




(leaf font
  :ensure nil
  :config
  (when (member "FiraCode Nerd Font Mono"
                (font-family-list))
    (set-face-attribute
     'default nil
     :family "FiraCode Nerd Font Mono"
     :height 120)

    (add-to-list
     'default-frame-alist
     '(font . "FiraCode Nerd Font Mono-12"))

    ;; 起動時のサイズ
    (add-to-list
     'default-frame-alist
     '(width . 140))

    (add-to-list
     'default-frame-alist
     '(height . 75))))


(leaf which-key
  :doc "Displays available keybindings in popup"
  :url "https://github.com/justbur/emacs-which-key"
  :ensure t
  :global-minor-mode which-key-mode)

(leaf ediff
  :doc "a comprehensive visual interface to diff & patch"
  :tag "builtin"
  :added "2023-12-23"
  :config
  (setq ediff-window-setup-function #'ediff-setup-windows-plain)
  (setq ediff-split-window-function #'split-window-horizontally))


(leaf dired
  :doc "directory-browsing commands"
  :tag "builtin" "files"
  :added "2023-12-23"
  :config
  (setq delete-by-moving-to-trash t)
  (with-eval-after-load "dired"
    (put 'dired-find-alternate-file 'disabled nil)
    (define-key dired-mode-map (kbd "RET") #'dired-find-alternate-file)))


(leaf cus-edit
  :doc "tools for customizing Emacs and Lisp packages"
  :tag "builtin" "faces" "help"
  :added "2023-12-23"
  :config
  (setq custom-file (concat user-emacs-directory "to-be-dumped.el")))

(leaf undo-tree
  :doc "Treat undo history as a tree"
  :url "https://www.dr-qubit.org/undo-tree.html"
  :ensure t
  :config
  (setq undo-tree-auto-save-history nil)
  (global-undo-tree-mode 1))


(leaf undo-fu
  :doc "Undo helper with redo"
  :url "https://codeberg.org/ideasman42/emacs-undo-fu"
  :ensure t
  :bind (("C-/" . undo-fu-only-undo)
         ("M-/" . undo-fu-only-redo))
  :custom
  (vundo-roll-back-on-quit . nil))

(leaf recentf
  :ensure t
  :config
  (setq recentf-save-file
        (expand-file-name "var/recentf-save.el" user-emacs-directory)
        recentf-max-saved-items 300
        recentf-max-menu-items 50
        recentf-auto-cleanup 'never
        recentf-exclude
        '("\\.cache/"
          "/cache/"
          "bookmarks"
          "recentf"
          "\\.png\\'"
          "\\.jpe?g\\'"
          "\\.org_archive\\'"
          "COMMIT_EDITMSG\\'"))

  (recentf-mode 1))


 (leaf mouse
   :doc "window system-independent mouse support"
   :tag "builtin" "mouse" "hardware"
   :added "2023-12-23"
   :custom
   (mouse-wheel-scroll-amount     . '(1 ((shift) . 1)))
   (mouse-wheel-progressive-speed . nil)
   ;; pixel-scroll-mode has a bug around GC, so I stop to use it.
   ;; https://github.com/seagle0128/doom-modeline/issues/199
   (scroll-step           . 1)
   (scroll-margin         . 0)
   (scroll-conservatively . 100000))

 ;; (leaf beacon
 ;;   :doc "A light that follows your cursor around so you don't lose it!"
 ;;   :url "https://github.com/Malabarba/beacon"
 ;;   :ensure t

 ;;                                           :custom (beacon-color . "#f1fa8c"))

(leaf move-text
  :doc "Move current line or region with M-up or M-down."
  :tag "edit"
  :url "https://github.com/emacsfodder/move-text"
  :added "2024-01-07"
  :ensure t
  :bind (("C-M-u" . move-text-up)
         ("C-M-n" . move-text-down)))


(leaf minimap
  :doc "Sidebar showing a \"mini-map\" of a buffer"
  :url "https://elpa.gnu.org/packages/minimap.html"
  :added "2024-12-13"
  :ensure t
  :config
  (setopt minimap-window-location 'right))


(leaf whole-line-or-region
  :doc "Operate on current line if region undefined"
  :url "https://github.com/purcell/whole-line-or-region"
  :added "2024-01-08"
  :ensure t
  :config
  (whole-line-or-region-global-mode))

(leaf mosey
  :doc "Mosey around your buffers"
  :req "emacs-24.4"
  :tag "convenience" "emacs>=24.4"
  :url "http://github.com/alphapapa/mosey.el"
  :added "2024-01-07"
  :ensure t
  :bind (("C-a" . mosey-backward-bounce)
         ("C-e" . mosey-forward-bounce)))


(leaf yasnippet
  :url "http://github.com/joaotavora/yasnippet"
  :ensure t
  :defer 
  :bind
  ("C-c y s" . yas-insert-snippet)
  ("C-c y v" . yas-visit-snippet-file)
  :config
  (yas-global-mode t))

(leaf yasnippet-snippets
  :url "https://github.com/AndreaCrotti/yasnippet-snippets"
  :ensure t
  :after yasnippet)

(leaf highlight-symbol
  :doc "Automatic & Manual symbol highlighting"
  :url "https://github.com/nschum/highlight-symbol.el"
  :ensure t
  :hook (prog-mode-hook . highlight-symbol-mode)
  :bind
  (("M-p"   . highlight-symbol-prev)
   ("M-n"   . highlight-symbol-next)
   ("M-s M-r" . highlight-symbol-query-replace))
  :config
  (setq highlight-symbol-idle-delay 0.3))


;; fill-column
(leaf visual-fill-column
  :doc "Centering & Wrap text visually"
  :url "https://codeberg.org/joostkremers/visual-fill-column"
  :ensure t
  :hook ((markdown-mode-hook org-mode-hook) . visual-fill-column-mode)
  :custom
  (visual-fill-column-width . 100)
  (visual-fill-column-center-text . t))

(leaf display-fill-column-indicator-mode
  :doc "Indicate maximum colum"
  :url "https://www.emacswiki.org/emacs/FillColumnIndicator"
  :hook ((markdown-mode-hook git-commit-mode-hook) . display-fill-column-indicator-mode))


(leaf highlight-indent-guides
  :ensure t
  :require t
  :diminish highlight-indent-guides-mode
  :custom
  ;(setq highlight-indent-guides-method . 'column)
  (highlight-indent-guides-method . 'character)
  (highlight-indent-guides-auto-character-face-per . 20)
  (highlight-indent-guides-character . ?\|)
  :hook
  (prog-mode-hook . highlight-indent-guides-mode)
  :config
  (setq highlight-indent-guides-auto-enabled nil)
  (set-face-background 'highlight-indent-guides-odd-face "darkgray")
  (set-face-background 'highlight-indent-guides-even-face "dimgray")
  (set-face-foreground 'highlight-indent-guides-character-face "dimgray"))


;; (leaf corfu-terminal
;;   :doc "Corfu popup on terminal"
;;   :url "https://codeberg.org/akib/emacs-corfu-terminal"
;;   :ensure t
;;   :require t
;;   :if (not (display-graphic-p))
;;   :config
;;   (corfu-terminal-mode +1))


(leaf nerd-icons-completion
  :doc "Add icons to completion candidates"
  :tag "lisp" "emacs>=25.1"
  :url "https://github.com/rainstormstudio/nerd-icons-completion"
  :ensure t
  :after marginalia
  :config
  (nerd-icons-completion-mode))
  

(leaf nerd-icons-corfu
  :ensure t
  :after corfu
  :config
  (with-eval-after-load 'corfu
    (add-to-list 'corfu-margin-formatters
                 #'nerd-icons-corfu-formatter)))

(leaf corfu
  :ensure t
  :custom
  (corfu-auto . t)
  (corfu-auto-prefix . 2)
  (corfu-auto-delay . 0.2)
  (corfu-cycle . t)
  (corfu-popupinfo-mode . nil)
  (tab-always-indent . nil)
  :bind
  (:corfu-map
   ("TAB" . corfu-insert)
   ("<tab>" . corfu-insert))
  :init
  (global-corfu-mode 1)
  :config
  (global-set-key (kbd "M-q") #'completion-at-point))


(leaf fix-gnus-faces
  :ensure nil
  :config
  (dolist (face '(gnus-group-news-low
                  gnus-group-news-low-empty
                  gnus-group-news-1
                  gnus-group-news-1-empty
                  gnus-group-news-2
                  gnus-group-news-2-empty
                  gnus-group-news-3
                  gnus-group-news-3-empty
                  gnus-group-news-4
                  gnus-group-news-4-empty
                  gnus-group-news-5
                  gnus-group-news-5-empty
                  gnus-group-news-6
                  gnus-group-news-6-empty))
    (when (facep face)
      (set-face-attribute face nil :inherit nil))))

(leaf cape
  :doc "completion at point extensions"
  :tag "wp" "completion" "matching" "convenience" "abbrev" "emacs>=27.1"
  :url "https://github.com/minad/cape"
  :ensure t
  :init
  ;; Add `completion-at-point-functions', used by `completion-at-point'.
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  ;; (add-to-list 'completion-at-point-functions #'cape-history)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  ;; (add-to-list 'completion-at-point-functions #'cape-tex)
  ;; (add-to-list 'completion-at-point-functions #'cape-sgml)
  ;; (add-to-list 'completion-at-point-functions #'cape-rfc1345)
  ;; (add-to-list 'completion-at-point-functions #'cape-abbrev)
  ;; (add-to-list 'completion-at-point-functions #'cape-ispell)
  ;; (add-to-list 'completion-at-point-functions #'cape-dict)
  ;; (add-to-list 'completion-at-point-functions #'cape-symbol)
  ;; (add-to-list 'completion-at-point-functions #'cape-line)
  )


(leaf quickrun
  :url "https://github.com/emacsorphanage/quickrun"
  :ensure t
  :bind
  ("C-x C-u" . quickrun-shell))


(leaf all-the-icons
  :ensure t
  :demand
  :custom (all-the-icons-scale-factor .  1.0))


(leaf treemacs-icons-dired
  :ensure t
  :demand
  :after treemacs
  :hook (dired-mode . treemacs-icons-dired-enable-once))

(leaf treemacs-all-the-icons
  :doc "All-the-icons integration for treemacs."
  :req "emacs-26.1" "all-the-icons-4.0.1" "treemacs-0.0"
  :tag "emacs>=26.1"
  :url "https://github.com/Alexander-Miller/treemacs"
  :added "2024-10-13"
  :emacs>= 26.1
  :ensure t
  :after all-the-icons treemacs)

(leaf all-the-icons-nerd-fonts
  :doc "Nerd font integration for all-the-icons."
  :req "emacs-28.1" "all-the-icons-5.0" "nerd-icons-0.0.1"
  :tag "lisp" "convenience" "emacs>=28.1"
  :url "https://github.com/mohkale/all-the-icons-nerd-fonts"
  :added "2024-10-13"
  :emacs>= 28.1
  :ensure t
  :after all-the-icons nerd-icons)

(leaf nerd-icons
  :doc "Emacs Nerd Font Icons Library."
  :req "emacs-24.3"
  :tag "lisp" "emacs>=24.3"
  :url "https://github.com/rainstormstudio/nerd-icons.el"
  :added "2024-10-15"
  :emacs>= 24.3
  :ensure t)

(leaf treemacs-nerd-icons
  :ensure t
  :require t
  :demand
  :config
  (treemacs-load-theme "nerd-icons"))

(leaf nerd-icons-dired
  :ensure t
  :hook (dired-mode-hook . nerd-icons-dired-mode))


(leaf treemacs-evil
  :ensure t
  :after (treemacs evil)
  :config
  (evil-set-initial-state 'treemacs-mode 'normal))

(leaf nerd-icons-ibuffer
  :ensure t
  :config
  (nerd-icons-ibuffer-mode 1))


(leaf neotree
  :url "https://github.com/jaypei/emacs-neotree"
  :ensure t
  :bind
  ("<f2>" . neotree-toggle)
  ("<f8>" . neotree-dir)
  :custom
  (neo-theme . 'icons)
  (neo-cwd-line-style    . 'icons)
  (neo-autorefresh       . t)
  (neo-show-hidden-files . t)
  (neo-mode-line-type    . nil)
  (neo-window-fixed-size . nil)
  :config
  (progn
    (setq neo-smart-open t)
    (setq neo-show-hidden-files t)
    (setq neo-theme (if (display-graphic-p) 'icons 'arrow))
    (setq neo-window-fixed-size nil)))
;;Treemacs


(leaf treemacs
  :ensure t
  :init
  (with-eval-after-load 'winum
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))
  :config
  (progn
    (setq treemacs-collapse-dirs                   (if treemacs-python-executable 3 0)
          treemacs-deferred-git-apply-delay        0.5
          treemacs-directory-name-transformer      #'identity
          treemacs-display-in-side-window          t
          treemacs-eldoc-display                   'simple
          treemacs-file-event-delay                2000
          treemacs-file-extension-regex            treemacs-last-period-regex-value
          treemacs-file-follow-delay               0.2
          treemacs-file-name-transformer           #'identity
          treemacs-follow-after-init               t
          treemacs-expand-after-init               t
          treemacs-find-workspace-method           'find-for-file-or-pick-first
          treemacs-git-command-pipe                ""
          treemacs-goto-tag-strategy               'refetch-index
          treemacs-header-scroll-indicators        '(nil . "^^^^^^")
          treemacs-hide-dot-git-directory          t
          treemacs-indentation                     2
          treemacs-indentation-string              " "
          treemacs-is-never-other-window           nil
          treemacs-max-git-entries                 5000
          treemacs-missing-project-action          'ask
          treemacs-move-forward-on-expand          nil
          treemacs-no-png-images                   nil
          treemacs-no-delete-other-windows         t
          treemacs-project-follow-cleanup          nil
          treemacs-persist-file                    (expand-file-name ".cache/treemacs-persist" user-emacs-directory)
          treemacs-position                        'left
          treemacs-read-string-input               'from-child-frame
          treemacs-recenter-distance               0.1
          treemacs-recenter-after-file-follow      nil
          treemacs-recenter-after-tag-follow       nil
          treemacs-recenter-after-project-jump     'always
          treemacs-recenter-after-project-expand   'on-distance
          treemacs-litter-directories              '("/node_modules" "/.venv" "/.cask")
          treemacs-project-follow-into-home        nil
          treemacs-show-cursor                     nil
          treemacs-show-hidden-files               t
          treemacs-silent-filewatch                nil
          treemacs-silent-refresh                  nil
          treemacs-sorting                         'alphabetic-asc
          treemacs-select-when-already-in-treemacs 'move-back
          treemacs-space-between-root-nodes        t
          treemacs-tag-follow-cleanup              t
          treemacs-tag-follow-delay                1.5
          treemacs-text-scale                      nil
          treemacs-user-mode-line-format           nil
          treemacs-user-header-line-format         nil
          treemacs-wide-toggle-width               70
          treemacs-width                           35
          treemacs-width-increment                 1
          treemacs-width-is-initially-locked       t
          treemacs-workspace-switch-cleanup        nil)

    ;; The default width and height of the icons is 22 pixels. If you are
    ;; using a Hi-DPI display, uncomment this to double the icon size.
    ;;(treemacs-resize-icons 44)
    ;; マウスクリック設定
    (define-key treemacs-mode-map [mouse-1]
            #'treemacs-single-click-expand-action)

    (define-key treemacs-mode-map [double-mouse-1]
            #'treemacs-RET-action)

    (with-eval-after-load 'evil
    (add-to-list 'evil-emacs-state-modes 'treemacs-mode))
    (treemacs-follow-mode t)
    (display-line-numbers-mode nil)
    (treemacs-filewatch-mode t)
    (treemacs-fringe-indicator-mode 'always)
    (when treemacs-python-executable
      (treemacs-git-commit-diff-mode t))

    (pcase (cons (not (null (executable-find "git")))
                 (not (null treemacs-python-executable)))
      (`(t . t)
       (treemacs-git-mode 'deferred))
      (`(t . _)
       (treemacs-git-mode 'simple)))

    (treemacs-hide-gitignored-files-mode nil))
  :bind
  (:global-map
        ("M-0"       . treemacs-select-window)
        ("C-x t 1"   . treemacs-delete-other-windows)
        ("C-x t t"   . treemacs)
        ("C-x t d"   . treemacs-select-directory)
        ("C-x t B"   . treemacs-bookmark)
        ("C-x t n"   . treemacs-create-file)
        ("C-x t o"   . treemacs-delete-file)
        ("C-x c d"   . treemacs-create-dir)
        ("C-x t C-t" . treemacs-find-file)
        ("C-x t M-t" . treemacs-find-tag)))


(leaf treemacs-projectile
  :doc "Projectile integration for treemacs"
  :url "https://github.com/Alexander-Miller/treemacs"
  :ensure t
  :after projectile treemacs)

(leaf treemacs-magit
  :doc "Magit integration for treemacs"
  :url "https://github.com/Alexander-Miller/treemacs"
  :ensure t
  :after treemacs pfuture magit
  :hook ((magit-post-commit
            git-commit-post-finish
            magit-post-stage
            magit-post-unstage)
         . treemacs-magit--schedule-update))

(leaf treemacs-tab-bar
  :url "https://github.com/Alexander-Miller/treemacs"
  :ensure t
  :after treemacs)

(leaf vertico
  :ensure t
  :custom
  (vertico-count . 20)
  (vertico-cycle . t)
  (enable-recursive-minibuffers . t)
  :init
  ;; vertico-mode はここで1回だけ有効化
  (vertico-mode 1)
  :config
  (define-key vertico-map (kbd "C-r") #'vertico-previous)
  (define-key vertico-map (kbd "C-s") #'vertico-next))


(leaf vertico-posframe
  :ensure t
  :after vertico
  :custom
  (vertico-posframe-border-width . 5)
  (vertico-posframe-parameters
   . '((left-fringe . 8)
       (right-fringe . 8)))
  :custom-face
  (vertico-posframe-border . '((t (:background "#323445"))))
  :config
  (vertico-posframe-mode 1))

(leaf consult
  :doc "Generate completion candidates and provide commands for completion"
  :url "https://github.com/minad/consult"
  :defer
  :ensure t
  :bind
  ("C-x b" . consult-buffer)
  ("M-g g" . consult-goto-line) ;; line number
  ("M-g o" . consult-outline)
  ("M-s f" . consult-find)
  ("M-s l" . consult-line)  ;; key word
  ("M-s g" . consult-grep)
  ("M-y"   . consult-yank-pop)
  ("C-M-s" . consult-line)
  :custom (consult-async-min-input . 1))

(leaf consult-flycheck
  :doc "Consult integration for Flycheck"
  :url "https://github.com/minad/consult-flycheck"
  :ensure t)

(leaf affe
  :doc "Asynchronous Fuzzy Finder"
  :url "https://github.com/minad/affe"
  :ensure t)

(leaf consult-ghq
  :doc "Consult integration for ghq (with affe)"
  :url "https://github.com/tomoya/consult-ghq"
  :ensure t)

(leaf marginalia
  :doc "Explain details of the consult candidates"
  :url "https://github.com/minad/marginalia"
  :global-minor-mode marginalia-mode
  :ensure t
  :custom-face
  (marginalia-documentation . '((t (:foreground "#6272a4")))))


(leaf orderless
  :doc "Completion style that matches multiple regexps"
  :url "https://github.com/oantolin/orderless"
  :ensure t
  :preface
  (defun flex-if-apostrophe (pattern _index _total)
    (when (string-suffix-p "'" pattern)
      `(orderless-flex . ,(substring pattern 0 -1))))
  (defun without-if-bang (pattern _index _total)
    (cond
     ((equal "!" pattern)
      '(orderless-literal . ""))
     ((string-prefix-p "!" pattern)
      `(orderless-without-literal . ,(substring pattern 1)))))
  :custom
  (completion-styles           . '(orderless))
  (orderless-style-dispatchers . '(flex-if-apostrophe
                                   without-if-bang)))

(leaf embark
  :doc "Mini-Buffer Actions Rooted in Keymaps Resources"
  :url "https://github.com/oantolin/embark"
  :ensure t
  :bind*
  ("M-a" . embark-act)
  :custom
  (prefix-help-command . #'embark-prefix-help-command)
  :config
  (setq embark-action-indicator
        (lambda (map _target)
          (which-key--show-keymap "Embark" map nil nil 'no-paging)
          #'which-key--hide-popup-ignore-command)
        embark-become-indicator embark-action-indicator))

(leaf embark-consult
  :ensure t
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

;;;;;;;;;;;;;;;;;;;;;;;;;
;;Web-mode Setting
;;;;;;;;;;;;;;;;;;;;;;;;;
(leaf web-mode
  :doc "major mode for editing web templates"
  :req "emacs-23.1"
  :tag "languages" "emacs>=23.1"
  :url "https://web-mode.org"
  :ensure t
  :mode ("\\.css\\'" "\\.p?html?\\'")
  :custom
  (web-mode-markup-indent-offset . 2)
  (web-mode-css-indent-offset . 2)
  (web-mode-code-indent-offset . 2)
  (web-mode-comment-style . 2)
  (web-mode-style-padding . 1)
  (web-mode-script-padding . 1)
  (web-mode-enable-auto-closing . t)
  (web-mode-enable-auto-pairing . t)
  (web-mode-auto-close-style . 2)
  (web-mode-tag-auto-close-style . 2)
  (indent-tabs-mode . nil)
  (tab-width . 2)
  (add-to-list 'eglot-server-programs '(web-mode "vls")))

(leaf add-node-modules-path
  :doc "Add node_modules to your exec-path"
  :tag "eslint" "node_modules" "node" "javascript"
  :url "https://github.com/codesuki/add-node-modules-path"
  :ensure t
  :commands add-node-modules-path)


(leaf jtsx
  :doc "Extends default support for JSX/TSX"
  :req "emacs-29.1"
  :tag "languages" "emacs>=29.1"
  :url "https://github.com/llemaitre19/jtsx"
  :emacs>= 29.1
  :ensure t
  :mode (("\\.jsx?\\'" . jtsx-jsx-mode)
         ("\\.tsx?\\'" . jtsx-tsx-mode))
  :commands jtsx-install-treesit-language
  :hook ((jtsx-jsx-mode-hook . hs-minor-mode)
         (jtsx-tsx-mode-hook . hs-minor-mode))
  :custom
  ;; Optional customizations
  ;; (js-indent-level 2)
  ;; (typescript-ts-mode-indent-offset 2)
  ;; (jtsx-switch-indent-offset 0)
  ;; (jtsx-indent-statement-block-regarding-standalone-parent nil)
  ;; (jtsx-jsx-element-move-allow-step-out t)
  ;; (jtsx-enable-jsx-electric-closing-element t)
  ;; (jtsx-enable-electric-open-newline-between-jsx-element-tags t)
  ;; (jtsx-enable-all-syntax-highlighting-features t)
  :config
  (defun jtsx-bind-keys-to-mode-map (mode-map)
    "Bind keys to MODE-MAP."
    (define-key mode-map (kbd "C-c C-j") 'jtsx-jump-jsx-element-tag-dwim)
    (define-key mode-map (kbd "C-c j o") 'jtsx-jump-jsx-opening-tag)
    (define-key mode-map (kbd "C-c j c") 'jtsx-jump-jsx-closing-tag)
    (define-key mode-map (kbd "C-c j r") 'jtsx-rename-jsx-element)
    (define-key mode-map (kbd "C-c <down>") 'jtsx-move-jsx-element-tag-forward)
    (define-key mode-map (kbd "C-c <up>") 'jtsx-move-jsx-element-tag-backward)
    (define-key mode-map (kbd "C-c C-<down>") 'jtsx-move-jsx-element-forward)
    (define-key mode-map (kbd "C-c C-<up>") 'jtsx-move-jsx-element-backward)
    (define-key mode-map (kbd "C-c C-S-<down>") 'jtsx-move-jsx-element-step-in-forward)
    (define-key mode-map (kbd "C-c C-S-<up>") 'jtsx-move-jsx-element-step-in-backward)
    (define-key mode-map (kbd "C-c j w") 'jtsx-wrap-in-jsx-element)
    (define-key mode-map (kbd "C-c j u") 'jtsx-unwrap-jsx)
    (define-key mode-map (kbd "C-c j d") 'jtsx-delete-jsx-node))
    
  (defun jtsx-bind-keys-to-jtsx-jsx-mode-map ()
      (jtsx-bind-keys-to-mode-map jtsx-jsx-mode-map))

  (defun jtsx-bind-keys-to-jtsx-tsx-mode-map ()
      (jtsx-bind-keys-to-mode-map jtsx-tsx-mode-map))

  (add-hook 'jtsx-jsx-mode-hook 'jtsx-bind-keys-to-jtsx-jsx-mode-map)
  (add-hook 'jtsx-tsx-mode-hook 'jtsx-bind-keys-to-jtsx-tsx-mode-map))


;;;;;;;;;;;;;;;;;;;;;;;;;
;;progrraming language
;;;;;;;;;;;;;;;;;;;;;;;;;
(leaf rainbow-mode
  :ensure t
  :blackout `((rainbow-mode . ,(format " %s" "\x1F308"))))

(leaf treesit
  :doc "tree-sitter utilities"
  :tag "builtin" "languages" "tree-sitter" "treesit"
  :added "2023-12-30")

(leaf treesit-auto
  :ensure t
  :custom
  (treesit-font-lock-level . 4)
  (global-treesit-auto-mode . t)
  :config
  (setq treesit-auto-install 'prompt))

;; Common Lisp / SLY

(leaf sly
  :ensure t
  :commands (sly sly-connect)
  :init
  (setq inferior-lisp-program "/opt/homebrew/bin/sbcl"
        sly-symbol-completion-mode nil
        sly-contribs '(sly-mrepl sly-asdf))
  :config
  ;; SLY REPLだけ Evil を無効化
  (add-hook 'sly-mrepl-mode-hook
            (lambda ()
              (evil-local-mode -1)
              (local-set-key (kbd "RET") #'sly-mrepl-return)
              (local-set-key (kbd "<return>") #'sly-mrepl-return)
              (local-set-key (kbd "C-<return>") #'sly-mrepl-return))))

(leaf sly-asdf
  :ensure t
  :after sly)

(leaf common-lisp-snippets
  :ensure t
  :after yasnippet)


(leaf eldoc
  :doc "Show function arglist or variable docstring in echo area"
  :tag "builtin"
  :added "2023-12-23"
  :config
  (add-hook 'cider-mode-hook 'eldoc-mode)
  (add-hook 'sly-mode-hook 'eldoc-mode)
  (add-hook 'lisp-mode-hook 'eldoc-mode)
  (add-hook 'lisp-interaction-mode 'eldoc-mode))


(leaf lisp-extra-font-lock
  :ensure t
  :init (lisp-extra-font-lock-global-mode 1))

;;scheme
(leaf geiser-gauche
  :doc "Gauche scheme support for Geiser"
  :req "emacs-26.1" "geiser-0.11.2"
  :tag "geiser" "scheme" "gauche" "languages" "emacs>=26.1"
  :url "https://gitlab.com/emacs-geiser/gauche"
  :added "2024-01-18"
  :emacs>= 26.1
  :ensure t
  :after geiser)

(leaf geiser
  :doc "GNU Emacs and Scheme talk to each other"
  :req "emacs-27.1" "project-0.8.1"
  :tag "geiser" "scheme" "languages" "emacs>=27.1"
  :url "https://gitlab.com/emacs-geiser/"
  :added "2024-01-18"
  :emacs>= 27.1
  :ensure t)


(leaf scheme
  :doc "Scheme (and DSSSL) editing mode"
  :tag "builtin"
  :added "2024-01-18"
  :config
  (setq scheme-program-name "gosh -i"))


;;clojure
(leaf cider
  :ensure t
  :after clojure-mode parseedn queue spinner sesma
  :config (progn
            (add-hook 'cider-mode-hook #'eldoc-mode)
            (setq nrepl-hide-special-buffers t)
            (setq cider-repl-wrap-history t)
            (setq cider-boot-parameters "cider repl -s wait")))

(leaf clj-refactor
  :disabled t
  :ensure t
  :if window-system
  :custom
  ((cljr-suppress-no-project-warning . t))
  :config
  (add-hook 'clojure-mode-hook
            (lambda ()
              (cljr-add-keybindings-with-prefix "C-c C-m"))))

(leaf clojure-snippets
  :doc "Yasnippets for clojure"
  :req "yasnippet-0.10.0"
  :tag "snippets"
  :added "2023-12-23"
  :ensure t
  :after yasnippet)

(leaf dash
  :doc "A modern list library for Emacs"
  :req "emacs-24"
  :tag "lisp" "extensions" "emacs>=24"
  :url "https://github.com/magnars/dash.el"
  :added "2023-12-23"
  :emacs>= 24
  :ensure t
  :config
  (defun my/find-cider-repl-buffer ()
    (-first
     (lambda (b)
       (with-current-buffer b
         (derived-mode-p 'cider-repl-mode)))
     (buffer-list))))

(leaf rainbow-delimiters
  :doc "Highlight brackets according to their depth"
  :tag "tools" "lisp" "convenience" "faces"
  :url "https://github.com/Fanael/rainbow-delimiters"
  :added "2023-12-23"
  :ensure t
  :init
  (progn
    (add-hook 'prog-mode-hook 'rainbow-delimiters-mode)))


(leaf flycheck-clj-kondo
  :ensure t
  :require t
  :config (dolist (checker '(clj-kondo-clj clj-kondo-cljs clj-kondo-cljc clj-kondo-edn))
            (setq flycheck-checkers (cons checker (delq checker flycheck-checkers)))))

(leaf flycheck-joker
  :ensure t
  :require t
  :config (dolist (checkers '((clj-kondo-clj . clojure-joker)
                              (clj-kondo-cljs . clojurescript-joker)
                              (clj-kondo-cljc . clojure-joker)
                              (clj-kondo-edn . edn-joker)))
            (flycheck-add-next-checker (car checkers) (cons 'error (cdr checkers)))))


(leaf elec-pair
  :doc "Automatic parenthesis pairing"
  :tag "builtin"
  :hook (prog-mode-hook . electric-pair-local-mode)
  :config
  (setq electric-pair-preserve-balance nil))

;; ;; (leaf smartparens
;; ;;   :require smartparens-config
;; (global-clipetty-mode)
;;   :ensure t
;; ;;   :custom (electric-pair-mode . nil)
;; ;;   :config
;; ;;   (setq sp-highlight-pair-overlay nil))


(leaf puni
  :doc "Parentheses Universalistic"
  :ensure t
  :global-minor-mode puni-global-mode
  :bind
  (puni-mode-map
   ("C-)" . puni-slurp-forward)
   ("C-}" . puni-barf-forward)
   ("M-(" . puni-wrap-round)
   ("M-s" . puni-splice)
   ("M-r" . puni-raise)
   ("M-U" . puni-splice-killing-backward)
   ("M-z" . puni-squeeze))
  :config
  ;; Dart / Flutter では puni を無効化
  (add-hook 'dart-mode-hook
            (lambda ()
              (puni-mode -1)))

  ;; minibuffer でも puni を無効化
  (add-hook 'minibuffer-setup-hook
            (lambda ()
              (when (bound-and-true-p puni-mode)
                (puni-mode -1)))))

(leaf eglot
  :doc "The Emacs Client for LSP servers"
  :ensure t
  :config
  (add-hook 'nim-mode-hook #'eglot-ensure)
  (add-hook 'python-mode-hook #'eglot-ensure)
  (add-hook 'rust-mode-hook #'eglot-ensure)
  (add-hook 'web-mode-hook #'eglot-ensure)
  (add-hook 'c++-mode-hook #'eglot-ensure)
  (add-hook 'java-mode-hook #'eglot-ensure)
  (add-hook 'go-mode-hook #'eglot-ensure)
  (add-hook 'c-mode-hook #'eglot-ensure))

(leaf eglot-java
  :doc "Java extension for the eglot LSP client."
  :req "emacs-26.1" "eglot-1.0" "jsonrpc-1.0.0"
  :tag "languages" "convenience" "emacs>=26.1"
  :url "https://github.com/yveszoundi/eglot-java"
  :added "2024-12-29"
  :emacs>= 26.1
  :ensure t
  :after eglot jsonrpc java-mode
  :config
  (add-hook 'java-mode-hook 'eglot-java-mode)
(with-eval-after-load 'eglot-java
  (define-key eglot-java-mode-map (kbd "C-c l n") #'eglot-java-file-new)
  (define-key eglot-java-mode-map (kbd "C-c l x") #'eglot-java-run-main)
  (define-key eglot-java-mode-map (kbd "C-c l t") #'eglot-java-run-test)
  (define-key eglot-java-mode-map (kbd "C-c l N") #'eglot-java-project-new)
  (define-key eglot-java-mode-map (kbd "C-c l T") #'eglot-java-project-build-task)
  (define-key eglot-java-mode-map (kbd "C-c l R") #'eglot-java-project-build-refresh)))


(leaf flycheck
  :doc "On-the-fly syntax checking"
  :req "emacs-25.1" "dash-2.12.1" "pkg-info-0.4" "let-alist-1.0.4" "seq-1.11"
  :tag "tools" "languages" "convenience" "emacs>=25.1"
  :url "http://www.flycheck.org"
  :added "2024-01-20"
  :emacs>= 25.1
  :ensure t
  :hook (php-mode-hook . flycheck-mode))

(leaf nim-mode
  :ensure t
  :require t
  :config
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs '(nim-mode . ("nimlsp")))))


(leaf rust-mode
  :doc "A major-mode for editing Rust source code"
  :req "emacs-25.1"
  :tag "languages" "emacs>=25.1"
  :url "https://github.com/rust-lang/rust-mode"
  :added "2024-10-13"
  :emacs>= 25.1
  :ensure t)


;;Python
(leaf python
  :doc "Python development environment"
  :url "https://wiki.python.org/moin/EmacsPythonMode"
  :mode ("\\.py\\'" . python-mode)
  :custom (python-indent-guess-indent-offset-verbose . nil)
  :hook (python-mode-hook . eglot-ensure))
  
(leaf yapfify
  :doc "Python formatter"
  :url "https://github.com/JorisE/yapfify"
  :ensure t
  :hook (python-mode-hook . yapf-mode))
  

;; Go
(leaf go-mode
  :doc "Go development environment"
  :url "https://github.com/dominikh/go-mode.el"
  :if (executable-find "go")
  :ensure t
  :mode "\\.go\\'"
  :custom
  (gofmt-command . "goimports")
  :hook
  (go-mode-hook
   . (lambda ()
       (add-hook 'before-save-hook #'gofmt-before-save t t)))
  :bind
  (:go-mode-map
   ("C-c C-n" . go-run)
   ("C-c C-m" . consult-make-in-project-root)))

(leaf gotest
  :doc "Run Go unit-tests"
  :url "https://github.com/nlamirault/gotest.el"
  :if (executable-find "go") ; $ brew install go
  :after go-mode
  :ensure t
  :require t
  :bind
  (:go-mode-map
   ("C-c t" . go-test-clean-and-current-test)
   ("C-c f" . go-test-clean-and-current-file)
   ("C-c T" . go-test-current-test)
   ("C-c F" . go-test-current-file)
   ("C-c a" . go-test-current-project))
  :preface
  (defun go-test-clean-and-current-test()
    (interactive)
    (progn
      (call-process-shell-command "go clean -testcache" nil 0)
      (go-test-current-test)))
  (defun go-test-clean-and-current-file()
    (interactive)
    (progn
      (call-process-shell-command "go clean -testcache" nil 0)
      (go-test-current-file))))
(leaf go-tag
  :doc "Generate & Edit field tags for golang struct fields"
  :url "https://github.com/brantou/emacs-go-tag"
  :if (executable-find "gomodifytags") ; $ go get github.com/fatih/gomodifytags
  :ensure t)
(leaf go-playground
  :doc "setup local Go playground for code snippets"
  :url "https://github.com/grafov/go-playground"
  :ensure t)


(leaf cargo
  :ensure t
  :after markdown-mode
  :hook (rust-mode . cargo-minor-mode))


(leaf cc-mode
  :doc "Mode for C, C++, Objective-C, Java, CORBA IDL (and the variants PSDL and CIDL), Pike and AWK code"
  :url "https://www.gnu.org/software/emacs/manual/html_mono/ccmode.html"
  :ensure t
  :custom (c-base-offset . 4)
  :bind   (:c-mode-base-map ("C-c C-n" . compile))
  ;; :hook   (c-mode-common-hook
  ;;          . (lambda ()
  ;;              (lsp-deferred)
  ;;              (c-set-style "stroustrup"))))
)

(leaf modern-cpp-font-lock
  :doc "Syntax highlighting support for `Modern C++' - until C++20 and Technical Specification"
  :url "https://github.com/ludwigpacifici/modern-cpp-font-lock"
  :ensure t
  :config (modern-c++-font-lock-global-mode t))


(leaf js2-mode
  :doc "Improved JavaScript editing mode"
  :url "https://github.com/mooz/js2-mode"
  :ensure t
  :mode "\\.js\\'")

(leaf typescript-mode
  :doc "Major-mode for editing Typescript-files"
  :url "https://github.com/emacs-typescript/typescript.el"
  :ensure t
  :mode "\\.ts\\'")

(leaf php-mode
  :ensure t
  :mode ("\\.php\\'" . php-mode)
  :hook (php-mode-hook . my-php-mode-setup)
  :config
  (defun my-php-mode-setup ()
    "Custom PHP mode settings."
    (setq tab-width 4)  ;; タブ幅を4に設定
    (setq c-basic-offset 4)  ;; インデント幅を4に設定
    (setq indent-tabs-mode nil)))  ;; スペースでインデント

;; Shell Script
(leaf fish-mode
  :doc "Major-mode for fish shell scripts"
  :url "https://github.com/wwwjfy/emacs-fish"
  :ensure t
  :mode "\\.fish\\'")

(leaf gptel
  :ensure t
  :config
  (setq gptel-api-key (getenv "OPENAI_API_KEY")))

;; ============================================================
;; Input Method 切り替えキー
;; ============================================================
(leaf mozc-keys
  :after mozc
  :bind
  ;; C-\ で ON/OFF（Emacs 標準の toggle-input-method）
  ("C-\\"  . toggle-input-method)
  ;; 半角/全角キー感覚で F9 でも切り替え
  ("<f9>"  . toggle-input-method)
  ;; Mozc を直接起動したい場合は下記を有効化
  ;; ("C-o" . mozc-mode)
  :hook
  ;; IME ON/OFF をカーソル色で視覚的にわかりやすく
  (input-method-activate-hook
   . (lambda () (set-cursor-color "#ff6347")))  ; ON = 赤 (tomato)
  (input-method-deactivate-hook
   . (lambda () (set-cursor-color "#7fffd4"))))  ; OFF = 水色 (aquamarine)


(leaf claude-code-ime-fix
  :after mozc
  :hook
  ;; vterm に入ったら IME を強制 OFF
  (vterm-mode-hook
   . (lambda ()
       (when current-input-method
         (deactivate-input-method))))
  ;; eat に入ったら IME を強制 OFF
  (eat-mode-hook
   . (lambda ()
       (when current-input-method
         (deactivate-input-method)))))


(leaf vterm
  :ensure t
  :custom
  ;; vterm 内では Emacs のキーバインドを最小限にする
  (vterm-keymap-exceptions
   . '("C-c" "C-x" "C-u" "C-g" "C-l" "M-x" "C-\\" "<f9>"))
  :config
  ;; vterm 内で C-\ を押してもMozcが起動しないようにする
  (add-hook 'vterm-mode-hook
            (lambda ()
              (setq-local input-method-function nil)
              (deactivate-input-method))))


(leaf japanese-input-helper
  :config
  (defun my/insert-japanese-to-vterm ()
    "ミニバッファで日本語を入力してvterm/eatに送信する."
    (interactive)
    (let ((text (read-string "日本語入力: ")))
      (cond
       ((derived-mode-p 'vterm-mode)
        (vterm-send-string text))
       ((derived-mode-p 'eat-mode)
        (eat-term-send-string eat-terminal text))
       (t
        (insert text)))))
  :bind
  ;; C-c j で日本語入力ヘルパーを呼び出す
  ("C-c j" . my/insert-japanese-to-vterm))

;; Terminal backend
(leaf vterm
  :ensure t)

;; (leaf claude-code-ide
;;   :vc (:url "https://github.com/manzaltu/claude-code-ide.el"
;;        :rev :newest)
;;   :init
;;   ;; vtermではなくeatを使う
;;   (setq claude-code-ide-terminal-backend 'eat)

;;   (add-to-list
;;    'display-buffer-alist
;;    '("\\*claude-code.*\\*"
;;      (display-buffer-reuse-window display-buffer-in-side-window)
;;      (side . right)
;;      (slot . 0)
;;      (window-width . 0.30)
;;      (window-parameters
;;       ((no-delete-other-windows . t)))))

;;   :bind ("C-c C-q" . claude-code-ide-menu)

;;   :config
;;   (claude-code-ide-emacs-tools-setup))

(leaf eat
  :ensure t
  :config
  (setq eat-term-scrollback-size 400000
        ring-bell-function #'ignore
        visible-bell nil))

;; (leaf claudemacs
;;   :vc (:url "https://github.com/cpoile/claudemacs"
;;        :rev :newest)
;;   :after eat
;;   :commands (claudemacs-transient-menu)
;;   :bind (("C-c q" . claudemacs-transient-menu)))


;;; ==========================================
;;; ClaudeMacs
;;; ==========================================

(leaf claudemacs
  :vc (:url "https://github.com/cpoile/claudemacs"
       :rev :newest)
  :after eat
  :commands (claudemacs-transient-menu)
  :bind
  (("C-c q" . claudemacs-transient-menu))
  :custom
  ((claudemacs-enable-bell-notifications . nil))
  :config
  (add-to-list
   'display-buffer-alist
   '("^\\*claudemacs"
     (display-buffer-in-side-window)
     (side . right)
     (window-width . 0.33))))
(define-key prog-mode-map (kbd "C-c q") #'claudemacs-transient-menu)

(leaf claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el"
       :rev :newest)
  :bind (("C-c C-q" . claude-code-ide-menu))
  :init
  (setq claude-code-ide-terminal-backend 'eat)
  (setq claude-code-ide-window-side 'right)
  (setq claude-code-ide-window-width 32)
  (setq claude-code-ide-use-side-window t)
  :config
  (claude-code-ide-emacs-tools-setup)
  (global-auto-revert-mode 1)
  (setq auto-revert-interval 1)
  (setq auto-revert-verbose nil)
  (setq global-auto-revert-non-file-buffers t)
  (setq auto-revert-check-vc-info t))

(leaf copilot
  :vc (:url "https://github.com/copilot-emacs/copilot.el"
       :rev :newest)
  :commands (copilot-mode copilot-login)
  :hook
  ;(prog-mode-hook . copilot-mode)
  :bind
  (("C-c C-o" . copilot-mode))
  :init
  (setq copilot-idle-delay 0.2)
  (setq copilot-indent-offset-warning-disable t)
  :config
  (defun my/copilot-tab ()
    (interactive)
    (if (and copilot-mode
             (fboundp 'copilot--overlay-visible)
             (copilot--overlay-visible))
        (copilot-accept-completion)
      (indent-for-tab-command)))
  (define-key copilot-mode-map (kbd "TAB") #'my/copilot-tab)
  (define-key copilot-mode-map (kbd "<tab>") #'my/copilot-tab)
  (define-key copilot-completion-map
              (kbd "C-TAB")
              #'copilot-accept-completion-by-word))

(setq copilot-indent-offset-warning-disable t)


;;; ==========================================
;;; Codex IDE
;;; ==========================================

(leaf codex-ide
  :vc (:url "https://github.com/dgillis/emacs-codex-ide"
       :rev :newest)
  :commands (codex-ide-menu)
  :bind
  (("C-c C-;" . codex-ide-menu)
   ("C-c C-s" . my/codex-focus))

  :config

  (add-to-list
   'display-buffer-alist
   '("Codex"
     (display-buffer-reuse-window
      display-buffer-in-side-window)
     (side . right)
     (window-width . 0.35)
     (slot . 0)))

  (defun my/codex-focus ()
    (interactive)
    (let ((buf
           (seq-find
            (lambda (b)
              (string-match-p
               "Codex"
               (buffer-name b)))
            (buffer-list))))
      (if buf
          (pop-to-buffer buf)
        (message "Codex buffer not found")))))

(with-eval-after-load 'evil
  (evil-set-initial-state
   'codex-ide-session-mode
   'emacs))

;; (leaf codex-ide
;;   :vc (:url "https://github.com/dgillis/emacs-codex-ide"
;;        :rev :newest)
;;   :bind (("C-c C-;" . codex-ide-menu)
;;          ("C-c C-s" . my/codex-focus))

;;   :config
;;   (add-to-list
;;    'display-buffer-alist
;;    '("Codex"
;;      (display-buffer-reuse-window display-buffer-in-side-window)
;;      (side . right)
;;      (window-width . 0.35)
;;      (slot . 0)))

;; Dart
(leaf dart-mode
  :ensure t
  :mode "\\.dart\\'")

;; LSP / Flutter
(leaf lsp-mode
  :ensure t
  :commands (lsp lsp-deferred)
  :custom
  (lsp-completion-provider . :none)
  (lsp-headerline-breadcrumb-enable . nil)
  :config
  (add-hook 'lsp-completion-mode-hook
            (lambda ()
              (setq-local completion-at-point-functions
                          (list #'lsp-completion-at-point)))))


(leaf lsp-dart
  :ensure t
  :after (lsp-mode dart-mode)
  :custom
  (lsp-dart-flutter-sdk-dir . "/opt/homebrew/share/flutter")
  (lsp-dart-sdk-dir . "/opt/homebrew/share/flutter/bin/cache/dart-sdk")
  :hook
  (dart-mode-hook . lsp-deferred))


;; ;; 補完
;; (leaf company
;;   :ensure t
;;   :hook (after-init-hook . global-company-mode))

;; Flutter操作
(leaf flutter
  :ensure t
  :after dart-mode
  :bind (:dart-mode-map
         ("C-c C-r" . flutter-run-or-hot-reload)
         ("C-c C-h" . flutter-hot-reload)
         ("C-c C-R" . flutter-hot-restart)
         ("C-c C-q" . flutter-quit)))


(provide 'init)
