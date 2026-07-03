;;; early-init.el --- -*- lexical-binding: t -*-

(menu-bar-mode -1)

(unless (and (display-graphic-p) (eq system-type 'darwin))
  (push '(menu-bar-lines . 0) default-frame-alist))

(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

(defvar file-name-handler-alist-original file-name-handler-alist)
(defvar ian/gc-cons-threshold (* 100 1024 1024))

(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      file-name-handler-alist nil
      site-run-file nil
      read-process-output-max (* 10 1024 1024)
      bidi-inhibit-bpa t
      package-enable-at-startup nil)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold ian/gc-cons-threshold
                  gc-cons-percentage 0.1
                  file-name-handler-alist file-name-handler-alist-original)))

(add-hook 'minibuffer-setup-hook
          (lambda ()
            (setq gc-cons-threshold most-positive-fixnum)))

(add-hook 'minibuffer-exit-hook
          (lambda ()
            (garbage-collect)
            (setq gc-cons-threshold ian/gc-cons-threshold)))

(setq byte-compile-warnings '(cl-functions))

(eval-when-compile
  (setq byte-compile-warnings '(cl-functions)))

(when (fboundp 'x-apply-session-resources)
  (advice-add 'x-apply-session-resources :override #'ignore))

(provide 'early-init)
;;; early-init.el ends here
