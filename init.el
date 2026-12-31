;;; init.el --- Personal Emacs configuration -*- lexical-binding: t; -*-

;;; Commentary:
;; A compact, modern development setup for Emacs 30+.
;; Languages: C/C++, Python, Java, Bash, Markdown, Rust.
;; Built around built-in tree-sitter modes, Eglot (LSP), Corfu/Vertico
;; completion, Consult search, Magit, and Apheleia format-on-save.

;;; Code:

;; ---------------------------------------------------------------------------
;; 1. Performance
;; ---------------------------------------------------------------------------
(setq gc-cons-threshold (* 256 1024 1024)
      gc-cons-percentage 0.6
      read-process-output-max (* 4 1024 1024)
      redisplay-skip-fontification-on-input t)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 64 1024 1024)
                  gc-cons-percentage 0.1)))

;; ---------------------------------------------------------------------------
;; 2. Disable backups / auto-save / lock files
;; ---------------------------------------------------------------------------
(setq make-backup-files nil
      backup-inhibited t
      auto-save-default nil
      auto-save-list-file-prefix nil
      create-lockfiles nil
      vc-make-backup-files nil)

;; ---------------------------------------------------------------------------
;; 3. PATH / exec-path (for GUI launches that miss shell config)
;; ---------------------------------------------------------------------------
(let* ((node-bin (car (sort (file-expand-wildcards
                             (expand-file-name "~/.nvm/versions/node/*/bin"))
                            (lambda (a b) (string> a b)))))
       (dirs (list (expand-file-name "~/.local/bin")
                   (expand-file-name "~/.pi/agent/bin")
                   node-bin)))
  (dolist (dir dirs)
    (when (and dir (file-directory-p dir))
      (add-to-list 'exec-path dir)
      (setenv "PATH" (concat dir ":" (getenv "PATH"))))))

;; ---------------------------------------------------------------------------
;; 4. Package management
;; ---------------------------------------------------------------------------
(require 'package)
(setq package-archives '(("gnu"    . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa"  . "https://melpa.org/packages/")))
(setq package-archive-priorities '(("melpa" . 30) ("gnu" . 20) ("nongnu" . 10)))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(require 'use-package)
(setq use-package-always-ensure t
      use-package-verbose nil)

;; Keep Customize out of init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (condition-case nil
      (load custom-file :nomessage)
    (error nil)))

;; Local secrets (API keys), excluded from git.
(let ((secrets (expand-file-name "secrets.el" user-emacs-directory)))
  (when (file-exists-p secrets)
    (load secrets :noerror :nomessage)))

;; ---------------------------------------------------------------------------
;; 5. Basic UI / behavior
;; ---------------------------------------------------------------------------
(setq inhibit-startup-screen t
      initial-scratch-message nil
      ring-bell-function 'ignore
      use-dialog-box nil
      use-short-answers t
      confirm-kill-processes nil
      echo-keystrokes 0.02
      max-mini-window-height 0.33
      scroll-conservatively 101
      scroll-margin 3
      scroll-preserve-screen-position t
      mouse-wheel-scroll-amount '(3 ((shift) . 1))
      mouse-wheel-progressive-speed nil
      sentence-end-double-space nil
      help-window-select t
      tab-always-indent 'complete
      split-width-threshold 100
      split-height-threshold nil
      window-combination-resize t
      windmove-wrap-around t
      auto-revert-verbose nil
      global-auto-revert-non-file-buffers t
      recentf-max-saved-items 300
      recentf-auto-cleanup 300
      history-length 1000
      kill-ring-max 200
      display-line-numbers-width-start t
      compilation-scroll-output 'first-error
      compilation-ask-about-save nil
      ediff-window-setup-function 'ediff-setup-windows-plain
      uniquify-buffer-name-style 'forward
      inhibit-compacting-font-caches t)

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 80
              truncate-lines nil
              cursor-in-non-selected-windows nil)

(prefer-coding-system 'utf-8)

;; Window / frame chrome
(menu-bar-mode -1)
(blink-cursor-mode 0)
;; Remove title bar / window decorations (GUI frames)
(add-to-list 'default-frame-alist '(undecorated . t))
(add-to-list 'initial-frame-alist '(undecorated . t))
(when (display-graphic-p)
  (tool-bar-mode -1)
  (scroll-bar-mode -1)
  (context-menu-mode 1)
  (condition-case nil
      (set-frame-parameter nil 'undecorated t)
    (error nil))
  (condition-case nil
      (set-frame-font "Maple Mono NF CN-15" t t)
    (error nil)))

;; Theme: Gruvbox hard
(use-package gruvbox-theme
  :config
  (load-theme 'gruvbox-dark-hard t))

;; Editing niceties
(delete-selection-mode 1)
(electric-pair-mode 1)
(setq electric-pair-preserve-balance t
      electric-pair-delete-adjacent-pairs t)
(show-paren-mode 1)
(setq show-paren-delay 0
      show-paren-style 'mixed)

(column-number-mode 1)
(global-display-line-numbers-mode 1)
(dolist (hook '(dired-mode-hook doc-view-mode-hook eshell-mode-hook
                shell-mode-hook term-mode-hook org-mode-hook
                markdown-mode-hook mark-graf-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode -1))))

(defun +my/prog-padding ()
  "Add breathing room around code buffers."
  (setq-local left-margin-width 2)
  (setq-local header-line-format (propertize " " 'face 'default)))
(add-hook 'prog-mode-hook #'+my/prog-padding)

(winner-mode 1)
(repeat-mode 1)
(global-auto-revert-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(setq savehist-additional-variables '(kill-ring search-ring regexp-search-ring))
(recentf-mode 1)
(global-so-long-mode 1)
(which-key-mode 1)
(setq which-key-idle-delay 0.3)
(editorconfig-mode 1)
(global-unset-key (kbd "C-z"))
(put 'narrow-to-region 'disabled nil)
(put 'upcase-region 'disabled nil)
(put 'downcase-region 'disabled nil)

(windmove-default-keybindings)
(global-set-key (kbd "C-x C-b") #'ibuffer)
(global-set-key (kbd "C-x C-j") #'dired-jump)
(global-set-key (kbd "M-/") #'hippie-expand)
(global-set-key (kbd "C-,") #'set-mark-command)
(global-set-key (kbd "C-c c") #'compile)
(global-set-key (kbd "C-c b") #'recompile)

(defun my-async-run (command)
  "Run COMMAND asynchronously, defaulting to ./a.out."
  (interactive (list (read-shell-command "Async shell command: " "./a.out")))
  (async-shell-command command))
(global-set-key (kbd "C-c x") #'my-async-run)

;; Dired
(setq dired-listing-switches "-alh --group-directories-first"
      dired-dwim-target t
      dired-recursive-copies 'always
      dired-recursive-deletes 'top
      delete-by-moving-to-trash t)
(add-hook 'dired-mode-hook (lambda () (dired-hide-details-mode 1)))
(with-eval-after-load 'dired
  (define-key dired-mode-map (kbd "a") #'dired-find-alternate-file)
  (put 'dired-find-alternate-file 'disabled nil))

;; ---------------------------------------------------------------------------
;; 6. Completion / minibuffer
;; ---------------------------------------------------------------------------
(use-package vertico
  :init (vertico-mode 1)
  :custom (vertico-cycle t))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles . (partial-completion orderless)))
                                   (eglot (styles . (orderless basic)))
                                   (consult-location (styles . (orderless))))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult
  :bind (("C-x b"   . consult-buffer)
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x 5 b" . consult-buffer-other-frame)
         ("M-g g"   . consult-goto-line)
         ("M-g i"   . consult-imenu)
         ("M-g I"   . consult-imenu-multi)
         ("M-s l"   . consult-line)
         ("M-s r"   . consult-ripgrep)
         ("M-s f"   . consult-find)
         ("M-y"     . consult-yank-pop))
  :custom
  (consult-async-min-input 2)
  (consult-line-numbers-widen t)
  (consult-narrow-key "<"))

(use-package corfu
  :init (global-corfu-mode 1)
  :custom
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-auto-delay 0.15)
  (corfu-cycle t)
  (corfu-preselect 'valid)
  (corfu-quit-at-boundary 'separator)
  (corfu-quit-no-match 'separator)
  (corfu-on-exact-match nil)
  (corfu-popupinfo-delay '(0.4 . 0.4))
  :config
  (corfu-popupinfo-mode 1))

(use-package corfu-terminal
  :after corfu
  :config
  (unless (display-graphic-p)
    (corfu-terminal-mode +1)))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-keyword)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file))

;; ---------------------------------------------------------------------------
;; 7. Git
;; ---------------------------------------------------------------------------
(use-package magit
  :bind (("C-x g" . magit-status)
         ("C-x G" . magit-dispatch))
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))

(use-package diff-hl
  :hook ((prog-mode . diff-hl-mode)
         (markdown-mode . diff-hl-mode)
         (mark-graf-mode . diff-hl-mode)
         (magit-post-refresh-hook . diff-hl-magit-post-refresh))
  :config (diff-hl-flydiff-mode 1))

;; ---------------------------------------------------------------------------
;; 8. Treesit / language modes
;; ---------------------------------------------------------------------------
(require 'treesit nil t)

(defun +my/remap-ts (source ts lang)
  "Remap SOURCE major mode to TS when tree-sitter grammar LANG is ready."
  (when (treesit-ready-p lang t)
    (add-to-list 'major-mode-remap-alist (cons source ts))))

(+my/remap-ts 'c-mode 'c-ts-mode 'c)
(+my/remap-ts 'c++-mode 'c++-ts-mode 'cpp)
(+my/remap-ts 'c-or-c++-mode 'c-or-c++-ts-mode 'cpp)
(+my/remap-ts 'python-mode 'python-ts-mode 'python)
(+my/remap-ts 'java-mode 'java-ts-mode 'java)
(+my/remap-ts 'sh-mode 'bash-ts-mode 'bash)
(+my/remap-ts 'rust-mode 'rust-ts-mode 'rust)

;; File associations (explicit, so they work even without extra packages)
(dolist (spec '(("\\.c\\'"    . c-mode)
                ("\\.h\\'"    . c-or-c++-mode)
                ("\\.cpp\\'"  . c++-mode)
                ("\\.cc\\'"   . c++-mode)
                ("\\.cxx\\'"  . c++-mode)
                ("\\.hpp\\'"  . c++-mode)
                ("\\.hh\\'"   . c++-mode)
                ("\\.hxx\\'"  . c++-mode)
                ("\\.py\\'"   . python-mode)
                ("\\.java\\'" . java-mode)
                ("\\.sh\\'"   . sh-mode)
                ("\\.bash\\'" . sh-mode)
                ("\\.zsh\\'"  . sh-mode)))
  (add-to-list 'auto-mode-alist spec))
(add-to-list 'auto-mode-alist
             (cons "\\.rs\\'" (if (treesit-ready-p 'rust t) 'rust-ts-mode 'rust-mode)))

;; --- C / C++ ---
(defun +my/c-setup ()
  (setq-local indent-tabs-mode nil
              tab-width 4
              c-ts-mode-indent-style 'k&r
              c-ts-mode-indent-offset 4
              fill-column 100))
(add-hook 'c-ts-mode-hook #'+my/c-setup)
(add-hook 'c++-ts-mode-hook #'+my/c-setup)
(add-hook 'c-mode-common-hook
          (lambda ()
            (setq-local c-basic-offset 4
                        indent-tabs-mode nil
                        fill-column 100)))

;; --- Python ---
(defun +my/python-setup ()
  (setq-local indent-tabs-mode nil
              tab-width 4
              python-indent-offset 4
              fill-column 88))
(add-hook 'python-ts-mode-hook #'+my/python-setup)
(add-hook 'python-mode-hook #'+my/python-setup)

;; --- Java ---
(defun +my/java-setup ()
  (setq-local indent-tabs-mode nil
              tab-width 4
              java-ts-mode-indent-offset 4
              fill-column 100))
(add-hook 'java-ts-mode-hook #'+my/java-setup)
(add-hook 'java-mode-hook
          (lambda ()
            (setq-local c-basic-offset 4
                        indent-tabs-mode nil
                        fill-column 100)))

;; --- Bash / sh ---
(defun +my/sh-setup ()
  (setq-local indent-tabs-mode nil
              tab-width 4
              sh-basic-offset 2
              sh-indentation 2
              fill-column 80))
(add-hook 'sh-mode-hook #'+my/sh-setup)
(add-hook 'bash-ts-mode-hook #'+my/sh-setup)

;; --- Rust ---
(defun +my/rust-setup ()
  (setq-local indent-tabs-mode nil
              tab-width 4
              rust-ts-mode-indent-offset 4
              fill-column 100))
(add-hook 'rust-ts-mode-hook #'+my/rust-setup)
(add-hook 'rust-mode-hook #'+my/rust-setup)

;; --- CMake ---
(use-package cmake-mode
  :mode (("CMakeLists\\.txt\\'" . cmake-mode)
         ("\\.cmake\\'"       . cmake-mode))
  :custom
  (cmake-tab-width 4)
  :hook
  (cmake-mode . (lambda ()
                  (setq-local indent-tabs-mode nil
                              tab-width 4
                              fill-column 100))))

;; ---------------------------------------------------------------------------
;; 9. Eglot (LSP)
;; ---------------------------------------------------------------------------
(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect nil)
  (eglot-send-changes-idle-time 0.5)
  (eglot-events-buffer-size 0)
  (eglot-extend-to-xref t)
  (eglot-confirm-server-initiated-edits nil)
  (eldoc-idle-delay 0.3)
  :config
  ;; Force Pyright (otherwise Eglot may prompt between pyright and ruff)
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((mark-graf-mode :language-id "markdown") . ("marksman" "server")))
  (add-to-list 'eglot-server-programs
               '((cmake-mode :language-id "cmake") . ("cmake-language-server")))
  ;; Inlay hints for Eglot-managed buffers
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (fboundp 'eglot-inlay-hints-mode)
                (eglot-inlay-hints-mode 1))))
  ;; Eglot buffer-local keys
  (define-key eglot-mode-map (kbd "C-c r") #'eglot-rename)
  (define-key eglot-mode-map (kbd "C-c a") #'eglot-code-actions)
  (define-key eglot-mode-map (kbd "C-c o") #'eglot-code-action-organize-imports)
  (define-key eglot-mode-map (kbd "C-c f") #'eglot-format)
  (define-key eglot-mode-map (kbd "C-c d") #'eldoc-doc-buffer)
  (define-key eglot-mode-map (kbd "C-c t") #'eglot-inlay-hints-mode))

(defun +my/eglot-hooks-for (server modes)
  "Enable Eglot in MODES if SERVER executable is available."
  (when (executable-find server)
    (dolist (hook modes)
      (add-hook hook #'eglot-ensure))))

(+my/eglot-hooks-for "clangd"
                     '(c-ts-mode-hook c++-ts-mode-hook c-mode-common-hook))
(+my/eglot-hooks-for "pyright-langserver"
                     '(python-ts-mode-hook python-mode-hook))
(+my/eglot-hooks-for "jdtls"
                     '(java-ts-mode-hook java-mode-hook))
(+my/eglot-hooks-for "bash-language-server"
                     '(bash-ts-mode-hook sh-mode-hook))
(+my/eglot-hooks-for "rust-analyzer"
                     '(rust-ts-mode-hook rust-mode-hook))
(+my/eglot-hooks-for "marksman"
                     '(mark-graf-mode-hook markdown-mode-hook))
(+my/eglot-hooks-for "cmake-language-server"
                     '(cmake-mode-hook))

;; ---------------------------------------------------------------------------
;; 10. Markdown (mark-graf: rendered when clean, source while editing)
;; ---------------------------------------------------------------------------
(defun +my/mark-graf-sync-view ()
  "Render Markdown when buffer is unmodified; show source while modified."
  (when (derived-mode-p 'mark-graf-mode)
    (if (buffer-modified-p)
        (when mark-graf--rendering-enabled
          (mark-graf-show-source))
      (unless mark-graf--rendering-enabled
        (mark-graf-show-rendered)))))

(defun +my/mark-graf-setup ()
  "Configure buffer-local Markdown live preview behavior."
  ;; View switching is driven by modified state, not cursor line.
  (remove-hook 'post-command-hook #'mark-graf--post-command t)
  (add-hook 'post-command-hook #'+my/mark-graf-sync-view nil t)
  (add-hook 'after-change-functions
            (lambda (&rest _) (+my/mark-graf-sync-view)) nil t)
  (add-hook 'after-save-hook #'+my/mark-graf-sync-view nil t)
  (add-hook 'after-revert-hook #'+my/mark-graf-sync-view nil t)
  (+my/mark-graf-sync-view))

(use-package mark-graf
  :mode (("\\.md\\'"       . mark-graf-mode)
         ("\\.markdown\\'" . mark-graf-mode))
  :custom
  (mark-graf-heading-scale '(1.8 1.5 1.3 1.15 1.05 1.0))
  (mark-graf-heading-use-variable-pitch nil)
  (mark-graf-display-images t)
  (mark-graf-image-max-width 700)
  (mark-graf-image-max-height 500)
  (mark-graf-text-width nil)
  (mark-graf-left-margin 0)
  (mark-graf-lazy-rendering t)
  :hook ((mark-graf-mode . visual-line-mode)
         (mark-graf-mode . +my/mark-graf-setup)))

;; ---------------------------------------------------------------------------
;; 11. Format on save (Apheleia)
;; ---------------------------------------------------------------------------
(use-package apheleia
  :custom
  (apheleia-log-only-errors t)
  :config
  ;; Use the globally installed prettier (default invokes npx)
  (setf (alist-get 'prettier apheleia-formatters)
        '("prettier" "--stdin-filepath" filepath))
  ;; clang-format wrapper: respect project .clang-format, else 4 spaces / 100 cols
  (setf (alist-get 'clang-format apheleia-formatters)
        '("clang-format-wrapper"
          "--assume-filename"
          (or (apheleia-formatters-local-buffer-file-name)
              (apheleia-formatters-mode-extension)
              ".c")))
  ;; shfmt: 2-space indent (matches sh-mode / bash-ts-mode setup)
  (setf (alist-get 'shfmt apheleia-formatters)
        '("shfmt" "-i" "2" "-filename" filepath "-"))
  (dolist (pair '((c-ts-mode       . clang-format)
                  (c++-ts-mode     . clang-format)
                  (c-mode          . clang-format)
                  (c++-mode        . clang-format)
                  (java-ts-mode    . clang-format)
                  (java-mode       . clang-format)
                  (python-ts-mode  . ruff)
                  (python-mode     . ruff)
                  (bash-ts-mode    . shfmt)
                  (sh-mode         . shfmt)
                  (rust-ts-mode    . rustfmt)
                  (rust-mode       . rustfmt)
                  (markdown-mode   . prettier)
                  (gfm-mode        . prettier)
                  (mark-graf-mode  . prettier)))
    (add-to-list 'apheleia-mode-alist pair))
  (apheleia-global-mode 1))

;; ---------------------------------------------------------------------------
;; 12. AI assistant (gptel + DeepSeek)
;; ---------------------------------------------------------------------------
;; Local secrets live in ~/.emacs.d/secrets.el, which is git-ignored.
(defun +my/gptel-deepseek-key ()
  "Return the DeepSeek API key from the local secrets file."
  (if (and (boundp '+my/deepseek-api-key)
           (stringp +my/deepseek-api-key)
           (not (string-empty-p +my/deepseek-api-key))
           (not (string= +my/deepseek-api-key "YOUR_DEEPSEEK_API_KEY")))
      +my/deepseek-api-key
    (user-error "Please set +my/deepseek-api-key in ~/.emacs.d/secrets.el")))

(use-package gptel
  :custom
  (gptel-stream t)
  (gptel-use-curl t)
  (gptel-model 'deepseek-flash)
  (gptel-api-key #'+my/gptel-deepseek-key)
  :config
  (require 'gptel-openai-extras)
  (setq gptel-backend
        (gptel-make-deepseek "DeepSeek"
          ;; Use `gptel-api-key' so interactive key entry also works.
          :key 'gptel-api-key
          :stream t))
  :bind
  (("C-c G" . gptel)
   ("C-c g" . gptel-send)
   ("C-c w" . gptel-rewrite)))

;;; init.el ends here
