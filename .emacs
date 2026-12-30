;;; -*- lexical-binding: t; -*-

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auth-source-save-behavior nil)
 '(custom-enabled-themes '(monokai-pro))
 '(custom-safe-themes
   '("6f4b6983793f064266b6df2e9244108abdee16acdf9733047e544b3d3012f4a2"
     default))
 '(package-selected-packages
   '(atom-one-dark-theme cape cmake-mode consult consult-dir
                         consult-eglot corfu corfu-terminal
                         dockerfile-mode doom-modeline eat embark
                         embark-consult go-mode gotest json-mode magit
                         material-theme monokai-pro-theme
                         monokai-theme orderless restclient rust-mode
                         sudo-edit symbol-overlay terraform-mode
                         treemacs vertico vterm yaml-mode)))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Noto Sans Mono" :height 120))))
 '(mode-line ((t (:background "#282c34" :foreground "#bbc2cf" :box nil))))
 '(mode-line-inactive ((t (:background "#21242b" :foreground "#5B6268" :box nil)))))

(custom-theme-set-faces
 'monokai-pro
 '(default ((t (:background "#080808" :foreground "#fcfcfa"))))
 '(fringe ((t (:background "#080808"))))
 '(font-lock-doc-face ((t (:foreground "#ffd866"))))                         ; yellow
 '(font-lock-doc-string-face ((t (:foreground "#ffd866"))))                  ; yellow
 '(font-lock-variable-name-face ((t (:foreground "#fc9867"))))               ; orange
 '(show-paren-match ((t (:background "#5b595c" :weight bold))))              ; fg-4
 '(eglot-highlight-symbol-face ((t (:background "#403e41" :weight bold))))   ; bg+2
 '(vertico-current ((t (:background "#403e41" :foreground "#ffd866" :weight bold :extend t))))  ; bg+2 + yellow
 '(vertical-border ((t (:foreground "#939293"))))                            ; fg-2
 '(minibuffer-prompt ((t (:foreground "#a9dc76" :weight bold))))             ; green
 '(magit-diff-hunk-heading ((t (:background "#39354e" :foreground "#ab9df2" :extend t))))  ; purple tint
 '(magit-diff-hunk-heading-highlight ((t (:background "#494466" :foreground "#ab9df2" :weight bold :extend t))))
 '(magit-section-highlight ((t (:background "#1c1a24" :extend t))))
 '(magit-diff-context-highlight ((t (:background "#1c1a24" :foreground "#c1c0c0" :extend t)))))

;;; Font
(set-fontset-font t 'japanese-jisx0208
                  (font-spec :family "Noto sans CJK JP"))

;;; Packages
(setq package-archives
      '(("gnu" . "http://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "http://melpa.org/packages/")))
(package-initialize)

;;; Eglot
(use-package eglot
  :hook (python-mode . eglot-ensure))

(defun my/eglot-imenu ()
  "Top-level-only, kind-grouped version of `eglot-imenu'."
  (unless (eglot-server-capable :documentSymbolProvider)
    (cl-return-from my/eglot-imenu))
  (let* ((res (eglot--request (eglot--current-server-or-lose)
                               :textDocument/documentSymbol
                               `(:textDocument ,(eglot--TextDocumentIdentifier))
                               :cancel-on-input non-essential))
         groups)
    (cl-loop for s across res
             do (cl-destructuring-bind (&key name range kind &allow-other-keys) s
                  (let* ((pos (car (eglot-range-region range)))
                         (kind-name (or (alist-get kind eglot--symbol-kind-names) "Other"))
                         (cell (assoc kind-name groups)))
                    (if cell
                        (push (cons name pos) (cdr cell))
                      (push (cons kind-name (list (cons name pos))) groups)))))
    (mapcar (lambda (g) (cons (car g) (nreverse (cdr g)))) (nreverse groups))))

(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (add-function :before-until (local 'imenu-create-index-function) #'my/eglot-imenu)))

(defun my/eglot-show-call-hierarchy-caller ()
  (interactive)
  (eglot-show-call-hierarchy 'incoming))

(defun my/eglot-show-call-hierarchy-callee ()
  (interactive)
  (eglot-show-call-hierarchy 'base))

;;; Go
(use-package go-mode
  :ensure t
  :commands go-mode
  :hook (go-mode . eglot-ensure)
  :config
  (setq gofmt-command "goimports")
  (add-hook 'before-save-hook 'gofmt-before-save))

(use-package gotest
  :after go-mode
  :bind (:map go-mode-map
              ("C-c t t" . go-test-current-test-verbose)
              ("C-c t f" . go-test-current-file-verbose)
              ("C-c t p" . go-test-current-project)))

(progn
  (defun go-test--with-verbose (fn)
    "Temporarily run go-test FN with '-v' flag."
    (cl-flet ((go-test--go-test-with-verbose (orig-fn args)
                (funcall orig-fn (concat "-v " args))))
      (advice-add 'go-test--go-test :around #'go-test--go-test-with-verbose)
      (unwind-protect
          (funcall fn)
        (advice-remove 'go-test--go-test #'go-test--go-test-with-verbose))))

  (defun go-test-current-test-verbose ()
    "Run `go-test-current-test` with -v flag temporarily."
    (interactive)
    (go-test--with-verbose #'go-test-current-test))

  (defun go-test-current-file-verbose ()
    "Run `go-test-current-file` with -v flag temporarily."
    (interactive)
    (go-test--with-verbose #'go-test-current-file)))

;;; json
(use-package json-mode
  :ensure t
  :mode (("\\.json\\'" . json-mode)
         ("\\.json\\.golden\\'" . json-mode))
  :config
  (setq json-reformat:indent-width 2))

;;; Dockerfile
(use-package dockerfile-mode
  :ensure t
  :mode "Dockerfile\\'")

;;; No backup
(setq make-backup-files nil)

;;; Just spaces
(setq-default tab-width 4 indent-tabs-mode nil)

;;; Truncate lines
(setq-default truncate-lines t)

;;; cc-mode
(setq c-basic-offset 4)
(defun my-cc-setup ()
  (c-set-offset 'innamespace [0]))
(add-hook 'c++-mode-hook 'my-cc-setup)

;;; Eglot over Tramp
(with-eval-after-load "tramp"
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;;; No zenkaku-space hilighted
(when (>= emacs-major-version 28)
  (setq nobreak-char-display nil))

;;; Suppress '<key> is undefined'
(when (string= system-type "gnu/linux")
  (global-set-key (kbd "<henkan>") 'ignore)
  (global-set-key (kbd "<muhenkan>") 'ignore)
  (global-set-key (kbd "<Hangul>") 'ignore)
  (global-set-key (kbd "<Hangul_Hanja>") 'ignore))

;;; Hide tool bar
(tool-bar-mode 0)

;;; Hide menu bar
(menu-bar-mode -1)

;;; Column number in mode line
(column-number-mode 1)

;;; Symbol font
(setq use-default-font-for-symbols nil)

;;; corfu
(use-package corfu
  :ensure t
  :init
  (setq corfu-auto t
        corfu-auto-delay 0.2
        corfu-auto-prefix 1
        corfu-cycle t
        corfu-preselect-first t
        tab-always-indent 'complete)
  (global-corfu-mode 1))
(use-package corfu-terminal
  :ensure t
  :if (not (display-graphic-p))
  :after corfu
  :config
  (corfu-terminal-mode +1))

;;; cape
(use-package cape
  :ensure t
  :hook ((prog-mode . %setup-cape)
         (lisp-interaction-mode . %setup-cape))
  :init
  (defun %setup-cape ()
    (add-to-list 'completion-at-point-functions #'cape-dabbrev)
    (add-to-list 'completion-at-point-functions #'cape-file)))

;;; vertico
(use-package vertico
  :ensure t
  :init
  (vertico-mode)
  :custom
  (vertico-count 16))

;;; recentf
(recentf-mode 1)
(setq recentf-max-saved-items 200)

;;; orderless
(use-package orderless
  :ensure t
  :init
  (setq completion-styles '(orderless)))

;;; project
(setq project-vc-extra-root-markers '(".project"))
(setq project-switch-commands #'project-dired)

;; consult
(use-package consult
  :ensure t
  :bind (("C-x l" . consult-locate)
         ("C-x f" . project-find-file)
         ("C-s"   . consult-line)
         ("C-c i" . consult-imenu)
         ("C-x b" . consult-buffer))
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :custom
  (consult-ripgrep-args
   "rg --hidden --glob=!.git/ --null --line-buffered --color=never \
       --max-columns=1000 --path-separator / \
       --smart-case --no-heading --with-filename \
       --line-number --search-zip"))

;;; treemacs
(use-package treemacs
  :ensure t
  :config
  (treemacs-load-theme "Default"))

;;; restclient
(use-package restclient
  :ensure t
  :mode ("\\.http\\'" . restclient-mode))

;;; symbol-overlay
(use-package symbol-overlay
  :ensure t
;  :hook (prog-mode . symbol-overlay-mode)
  :bind (("M-i" . symbol-overlay-put)
         ("M-n" . symbol-overlay-jump-next)
         ("M-p" . symbol-overlay-jump-prev)))

;;; doom-modeline
(use-package doom-modeline
  :ensure t
  :hook (after-init . doom-modeline-mode)
  :init
  (setq doom-modeline-height 25)
  (setq doom-modeline-bar-width 3)
  (setq doom-modeline-icon t)
  (setq doom-modeline-lsp nil)
  (setq doom-modeline-major-mode-icon nil))
;;; embark
(use-package embark
  :ensure t
  :bind
  (;("C-." . embark-act)
   ("M-o" . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))
  :init
  (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :demand t)

;;; sudo-edit
(use-package sudo-edit
  :ensure t)

;;; auto-revert
(global-auto-revert-mode 1)

(defun my/git-permalink-current-line ()
  (interactive)
  (let* ((line (line-number-at-pos))
         (commit (string-trim
                  (shell-command-to-string "git rev-parse HEAD")))
         (remote (string-trim
                  (shell-command-to-string
                   "git config --get remote.origin.url")))
         (path (file-relative-name buffer-file-name
                                   (vc-root-dir)))
         (url (replace-regexp-in-string
               "\\`git@\\([^:]+\\):\\(.+\\)\\.git\\'"
               "https://\\1/\\2"
               remote)))
    (kill-new
     (format "%s/blob/%s/%s#L%d"
             url commit path line))
    (message "Copied permalink")))

