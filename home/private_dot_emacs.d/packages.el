;; -*- lexical-binding: t; -*-

(use-package auto-dark
  :ensure t
  :when (eq system-type 'gnu/linux)
  :custom
  (auto-dark-themes '((fjord-dark) (fjord-light)))
  :config
  (defun my/server-auto-dark (frame)
    (with-selected-frame frame
      (when (display-graphic-p)
        (auto-dark-mode 1)
        (remove-hook 'after-make-frame-functions #'my/server-auto-dark))))
  (add-hook 'after-make-frame-functions #'my/server-auto-dark))

(use-package buffer-terminator
  :ensure t
  :custom
  (buffer-terminator-verbose 'inhibit-message)
  (buffer-terminator-inactivity-timeout (* 60 60)) ; 1 hour
  (buffer-terminator-mode t))

(use-package consult
  :ensure t
  :bind
  ("C-x 4 b" . consult-buffer-other-window)
  ("C-x b" . consult-buffer)
  ("M-g g" . consult-goto-line)
  ("M-g i" . consult-imenu)
  ("M-s l" . consult-line)
  ("M-s L" . consult-line-multi)
  ("M-s g" . consult-ripgrep)
  ("M-y" . consult-yank-pop))

(use-package doom-modeline
  :ensure t
  :init
  (doom-modeline-mode t))

(use-package elfeed
  :ensure t
  :config
  (defun my/elfeed-quit ()
    (interactive)
    (quit-window)
    (elfeed-db-unload))
  :hook
  (elfeed-show-mode . (lambda () (text-scale-set 1)))
  :bind
  (:map elfeed-search-mode-map
	("q" . my/elfeed-quit)))

(use-package elfeed-org
  :ensure t
  :custom
  (rmh-elfeed-org-files (list (concat my-org-directory "/elfeed.org")))
  :config
  (elfeed-org))

(use-package elpher
  :ensure t
  :custom
  (elpher-default-url-type "gemini")
  :bind
  (:map elpher-mode-map
        ("RET" . elpher-follow-current-link)
        ("l" . elpher-back)
        ("n" . elpher-next-link)
        ("p" . elpher-prev-link)
        ("b" . elpher-bookmark-current)))

(use-package exec-path-from-shell
  :ensure t
  :config
  (when (daemonp)
    (dolist (var '("SSH_AUTH_SOCK"))
      (add-to-list 'exec-path-from-shell-variables var))
    (exec-path-from-shell-initialize)))

(use-package gemini-mode
  :ensure t)

(use-package ghostel
  :ensure t
  :bind ("C-`" . my/toggle-ghostel-panel)
  :init
  (defun my/toggle-ghostel-panel ()
    "Toggle a ghostel terminal in a side window along the bottom of the frame."
    (interactive)
    (if-let* ((win (seq-find
                    (lambda (w)
                      (and (eq (window-parameter w 'window-side) 'bottom)
                           (with-current-buffer (window-buffer w)
                             (derived-mode-p 'ghostel-mode))))
                    (window-list))))
        (delete-window win)
      (let ((display-buffer-overriding-action
             '((display-buffer-in-side-window)
               (side . bottom)
               (slot . 0)
               (window-height . 0.33)
               (dedicated . t)
               (preserve-size . (nil . t)))))
        (ghostel-project)))))

(use-package helpful
  :ensure t
  :bind
  (:map help-map
	("f" . helpful-callable)
	("h" . helpful-at-point)
	("k" . helpful-key)
	("v" . helpful-variable)
	("x" . helpful-command))
  :config
  (add-to-list 'display-buffer-alist
               `((derived-mode . helpful-mode)
		 (display-buffer-reuse-window
		  display-buffer-in-side-window)
		 (side . right)
		 (slot . 0)
		 (window-width . 0.5))))

(use-package inf-ruby
  :ensure t
  :bind (:map inf-ruby-minor-mode-map
              ("C-c C-s" . inf-ruby-console-auto)))

(use-package just-mode
  :ensure t)

(use-package magit
  :ensure t)

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . gfm-mode))

(use-package nael
  :ensure t
  :hook
  (nael-mode . abbrev-mode)
  (nael-mode . eglot-ensure))

(use-package nerd-icons :ensure t)

(use-package nerd-icons-dired
  :ensure t
  :hook
  (dired-mode . nerd-icons-dired-mode))

(use-package nerd-icons-ibuffer
  :ensure t
  :hook (ibuffer-mode . nerd-icons-ibuffer-mode))

(use-package perspective
  :ensure t
  :bind
  ("C-x C-b" . persp-list-buffers)
  :custom
  (persp-mode-prefix-key (kbd "C-c p"))
  (persp-sort 'oldest)
  (persp-state-default-file (locate-user-emacs-file "persp-state"))
  :init
  (persp-mode)
  :config
  (dolist (n (number-sequence 1 9))
    (keymap-global-set (format "s-%d" n)
                       (lambda () (interactive) (persp-switch-by-number n))))
  (define-advice project-switch-project (:before (dir) persp)
    (persp-switch (project-name (project-current nil dir))))
  (add-hook 'kill-emacs-hook #'persp-state-save)
  (with-eval-after-load 'consult
    (consult-customize consult-source-buffer :hidden t :default nil)
    (add-to-list 'consult-buffer-sources persp-consult-source)))

(use-package super-save
  :ensure t
  :custom
  (super-save-mode t))

;; TODO: Update to Non-GNU ELPA once it releases there.
(use-package tramp-rpc
  :ensure t
  :after tramp
  :vc (:url "https://github.com/ArthurHeymans/emacs-tramp-rpc"
       :rev :newest
       :lisp-dir "lisp"))

(use-package zig-mode
  :ensure t)

;; Lisps

;;; Clojure
(use-package cider
  :ensure t)

(use-package clojure-mode
  :ensure t
  :custom
  (clojure-indent-style 'always-indent)
  (clojure-indent-keyword-style 'always-indent)
  (clojure-enable-indent-specs nil))

;;; Scheme
(use-package geiser-guile
  :ensure t)

;;; Common Lisp
(use-package sly
  :ensure t
  :init
  (let ((helper (expand-file-name "~/.roswell/helper.el")))
    (when (file-exists-p helper)
      (load helper))))
