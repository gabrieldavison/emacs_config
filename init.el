(add-to-list 'load-path "~/.emacs.d/lisp/")

;;ui element
(menu-bar-mode -1)  ; Leave this one on if you're a beginner!
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; Display line numbers in every buffer
(global-display-line-numbers-mode 1)

(setq ring-bell-function 'ignore)

;; Silence noisy native-compilation warnings from third-party packages
(setq native-comp-async-report-warnings-errors 'silent)

;; Thicker, mouse-draggable window dividers (used to resize NeoTree, etc.)
(setq window-divider-default-places t
      window-divider-default-right-width 4
      window-divider-default-bottom-width 1)
(window-divider-mode 1)

;; Clickable tabs at the top of the frame (C-x t 2 to open, C-x t 0 to close)
(tab-bar-mode 1)

;; Smooth pixel-level scrolling with trackpad / mouse wheel
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

;; Start directly in *scratch* instead of the GNU Emacs welcome screen.
(setq inhibit-startup-screen t
      ;; Start with only the *scratch* buffer visible.
      initial-buffer-choice t)


;; Backup settings — keep history, don't delink hardlinks
(setq backup-by-copying t
      delete-old-versions t
      version-control t
      kept-new-versions 20
      kept-old-versions 5)

;; no-littering: redirect backups, auto-saves, lock files, package caches,
;; recentf, savehist, projectile bookmarks, etc. into ~/.emacs.d/var/ and etc/
;; instead of cluttering ~/.emacs.d/ root or sitting next to edited files.
(use-package no-littering
  :ensure t
  :config
  ;; Send auto-save files to var/ as well (no-littering doesn't do this by default)
  (setq auto-save-file-name-transforms
        `((".*" ,(no-littering-expand-var-file-name "auto-save/") t)))
  ;; Lock files (.#filename) — also redirect into var/ instead of next to source
  (when (boundp 'lock-file-name-transforms)
    (setq lock-file-name-transforms
          `((".*" ,(no-littering-expand-var-file-name "lock-files/") t))))
  ;; Move the custom-set-variables block out of init.el into its own file
  (setq custom-file (no-littering-expand-etc-file-name "custom.el"))
  (when (file-exists-p custom-file)
    (load custom-file)))



;; Initialize package sources
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))
;; Prefer the stable NonGNU ELPA build of Magit over MELPA snapshots.
(setq package-pinned-packages '((magit . "nongnu")))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Initialize use-package
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)  ;; Auto-install packages if not present

;; Evil Mode
(use-package evil
  :init      ;; tweak evil's configuration before loading it
  (setq evil-want-integration t) ;; This is optional since it's already set to t by default.
  (setq evil-want-keybinding nil)
  (setq evil-vsplit-window-right t)
  (setq evil-split-window-below t)
  :config    ;; tweak evil after loading it
  (evil-mode 1))

;; If you want evil-collection (for better evil integration with many modes)
(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;; ============================================================
;; NeoTree - Left-hand file browser (like VSCode's Explorer)
;; ============================================================
(use-package neotree
  :ensure t
  :config
  ;; Show NeoTree on the left side
  (setq neo-window-position 'left)
  ;; Set width of the sidebar
  (setq neo-window-width 26)
  ;; Allow resizing the NeoTree window by dragging its divider
  (setq neo-window-fixed-size nil)
  ;; Show hidden files
  (setq neo-show-hidden-files t)
  ;; Use nice icons if all-the-icons is available
  (setq neo-theme (if (display-graphic-p) 'icons 'arrow))
  ;; Auto-refresh on file changes
  (setq neo-autorefresh t)
  ;; Follow current file in NeoTree
  (setq neo-smart-open t)
  ;; Show git info in NeoTree (if projectile is loaded)
  (setq neo-vc-integration nil)
  :bind
  ;; Toggle NeoTree with F8 (same as VSCode: Cmd+B / Ctrl+B)
  ("<f8>" . neotree-toggle)
  ("C-c n" . neotree-toggle)
  :init
  ;; Open NeoTree on startup (after frame is ready)
  (add-hook 'window-setup-hook #'neotree-show))

;; Optional: all-the-icons makes NeoTree look much prettier (like VSCode icons)
(use-package all-the-icons
  :ensure t
  :if (display-graphic-p))

;; ============================================================
;; Minimap - Right-hand minimap (like VSCode's minimap)
;; ============================================================
(use-package minimap
  :ensure t
  :config
  ;; Toggle minimap on/off
  (setq minimap-width-fraction 0.025)   ;; Width relative to window (2.5%)
  (setq minimap-minimum-width 10)        ;; Minimum pixel width
  (setq minimap-always-recenter nil)     ;; Don't always recenter
  (setq minimap-update-delay 0.2)        ;; Slight delay for performance
  (setq minimap-window-location 'right)  ;; Explicitly place minimap on the right
  :bind
  ("<f9>" . minimap-mode)              ;; Toggle minimap with F9
  :init
  ;; Enable minimap automatically when visiting files
  (add-hook 'find-file-hook #'minimap-mode))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(magit request code-sender projectile go-eldoc flycheck lsp-ui typescript-mode go-mode company lsp-mode markdown-mode evil-collection evil neotree minimap all-the-icons)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(use-package markdown-mode
  :ensure t
  :mode ("\\.i\\.md\\'" . (lambda ()
                            (markdown-mode)
                            (imd-mode 1))))

;; Auto-reloading mode for .i.md files

(define-minor-mode imd-mode
  "Minor mode for .i.md files with auto-reloading when modified externally."
  :lighter " IMD"
  (if imd-mode
      (progn
        (global-auto-revert-mode 1)
        (auto-revert-mode 1)
        ;; Make it super aggressive about reverting
        (setq auto-revert-use-notify nil)
        (setq auto-revert-verbose t)  ;; Let's see when it reloads
        (setq-local auto-revert-interval 1)
        (setq-local revert-without-query '(".*"))
        (message "imd-mode enabled with auto-revert"))
    (auto-revert-mode -1)))

(use-package markdown-mode
  :ensure t
  :mode ("\\.i\\.md\\'" . (lambda ()
                            (markdown-mode)
                            (imd-mode 1))))

;; Basic setup with use-package
(use-package lsp-mode
  :init
  (setq lsp-keymap-prefix "C-c l")
  :hook
  ((go-mode . lsp-deferred)
   (typescript-mode . lsp-deferred)
   (lsp-mode . lsp-enable-which-key-integration))
  :commands (lsp lsp-deferred))

;; Company mode for completion
(use-package company
  :hook (lsp-mode . company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.0))

;; Go mode
(use-package go-mode)

;; TypeScript mode
(use-package typescript-mode
  :mode "\\.ts\\'"
  :config
  (setq typescript-indent-level 2))

;; Optional but recommended packages
(use-package lsp-ui
  :commands lsp-ui-mode)

(use-package flycheck
  :init (global-flycheck-mode))

;; For Go specifically
(use-package go-eldoc
  :hook (go-mode . go-eldoc-setup))

;; ============================================================
;; Completion stack: Vertico + Orderless + Consult + Marginalia
;; - Vertico:    vertical minibuffer UI
;; - Orderless:  fuzzy / space-separated matching
;; - Consult:    enhanced search commands (ripgrep, line, buffer, etc.)
;; - Marginalia: rich annotations in the minibuffer
;; ============================================================
(use-package vertico
  :ensure t
  :init (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init (marginalia-mode))

(use-package consult
  :ensure t
  :bind
  (("C-s"   . consult-line)            ;; fuzzy search in current buffer
   ("C-x b" . consult-buffer)          ;; switch buffer with preview
   ("M-y"   . consult-yank-pop)        ;; browse kill ring
   ("C-c r" . consult-ripgrep)         ;; project-wide content search
   ("C-c f" . consult-find)))          ;; project-wide filename search

;; For project management
(use-package projectile
  :diminish projectile-mode
  :config
  (projectile-mode)
  ;; When switching projects, open NeoTree at the project root
  (setq projectile-switch-project-action 'neotree-projectile-action)
  :bind-keymap ("C-c p" . projectile-command-map))

;; Git porcelain inside Emacs
(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

 (use-package code-sender
   :load-path "~/.emacs.d/lisp"
   :init
   (unless (package-installed-p 'request)
     (package-refresh-contents)
    (package-install 'request))
   :custom
   (code-sender-target-url "http://localhost:8080/mutators")
   :bind (:map code-sender-mode-map
               ("C-c C-s" . code-sender-send-region)
               ("C-c C-e" . code-sender-eval-buffer)))


(provide 'init)
