;;; eat-side-window.el --- Project-aware side-window sessions for eat -*- lexical-binding: t -*-

;; Author: Guillermo Reyna <guillereyna> 
;; Version: 0.1.0
;; Package-Requires: ((emacs "28.1") (eat "0.9"))
;; Keywords: terminals, tools
;; SPDX-License-Identifier: MIT
;; URL: https://github.com/guillereyna/eat-side-window

;;; Commentary:

;; Opens eat terminal sessions in a right-side window, scoped to the
;; current project root.  Adds ergonomic char-mode bindings for
;; window management without leaving the terminal.

;;; Code:

(require 'eat)
(require 'project)

;;; Customization

(defgroup eat-side-window nil
  "Project-aware side-window sessions for eat."
  :group 'eat)

(defcustom eat-side-window-root-function
  (lambda ()
    (when-let ((proj (project-current)))
      (project-root proj)))
  "Function returning the project root, or nil to use `default-directory'."
  :type 'function
  :group 'eat-side-window)

(defcustom eat-side-window-width 0.5
  "Fraction of frame width for the side window."
  :type 'float
  :group 'eat-side-window)

(defcustom eat-side-window-shell-program
  (or (getenv "ESHELL") shell-file-name)
  "Shell program to run in eat sessions."
  :type 'string
  :group 'eat-side-window)

;;; Internal state

(defvar-local eat-side-window--managed nil
  "Non-nil if this buffer is managed by eat-side-window.")

;;; Internal helpers

(defun eat-side-window--root ()
  (or (ignore-errors (funcall eat-side-window-root-function))
      default-directory))

(defun eat-side-window--display-action ()
  `((display-buffer-reuse-window display-buffer-in-side-window)
    (side . right) (slot . 0) (window-width . ,eat-side-window-width)))

(defun eat-side-window--kill ()
  (interactive)
  (when-let ((proc (get-buffer-process (current-buffer))))
    (set-process-query-on-exit-flag proc nil))
  (if (> (count-windows) 1)
      (kill-buffer-and-window)
    (kill-current-buffer)))

(defun eat-side-window--pop-out ()
  (interactive)
  (let ((buf (current-buffer)))
    (when (window-parameter nil 'window-side)
      (delete-window)
      (switch-to-buffer buf))
    (delete-other-windows)))

(defun eat-side-window--setup-visuals ()
  (display-line-numbers-mode 0)
  (set-window-fringes nil 0 0)
  (add-hook 'window-configuration-change-hook
            (lambda () (set-window-fringes nil 0 0))
            nil t))

;;; Session management

;;;###autoload
(defun eat-side-window-open (type &optional program)
  "Open an eat session of TYPE running PROGRAM in a side window.
TYPE is a string used to name the buffer.  PROGRAM defaults to
`eat-side-window-shell-program'."
  (let* ((root (eat-side-window--root))
         (buf-name (format "*eat-%s[%s]*" type
                           (file-name-nondirectory (directory-file-name root))))
         (buf (get-buffer buf-name)))
    (if (and buf (process-live-p (get-buffer-process buf)))
        (pop-to-buffer buf (eat-side-window--display-action))
      (when buf (kill-buffer buf))
      (let ((default-directory root))
        (pop-to-buffer (get-buffer-create buf-name) (eat-side-window--display-action))
        (setq-local eat-side-window--managed t)
        (setq-local eat-term-name "xterm-256color")
        (eat-mode)
        (eat-exec (current-buffer) buf-name "/usr/bin/env" nil
                  (list "sh" "-c" (or program eat-side-window-shell-program)))))))

;;;###autoload
(defun eat-side-window-shell ()
  "Open a shell session in a side window at the project root."
  (interactive)
  (eat-side-window-open "shell"))

;;; Minor mode (char-mode bindings)

(defvar eat-side-window-char-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "C-M-k") #'eat-side-window--kill)
    (define-key map (kbd "C-M-0") #'delete-window)
    (define-key map (kbd "C-M-1") #'eat-side-window--pop-out)
    (define-key map (kbd "C-M-y") #'eat-yank)
    (define-key map (kbd "C-M-w") #'kill-ring-save)
    (define-key map (kbd "M-S-<left>")  #'windmove-left)
    (define-key map (kbd "M-S-<right>") #'windmove-right)
    (define-key map (kbd "M-S-<up>")    #'windmove-up)
    (define-key map (kbd "M-S-<down>")  #'windmove-down)
    map)
  "Keymap active in `eat-char-mode' when `eat-side-window-mode' is on.")

;;;###autoload
(define-minor-mode eat-side-window-mode
  "Apply side-window bindings to eat char-mode."
  :lighter " ESW"
  :keymap eat-side-window-char-mode-map)

;;; Setup

(add-hook 'eat-mode-hook
          (lambda ()
            (when eat-side-window--managed
              (eat-side-window--setup-visuals))))
(add-hook 'eat-exec-hook
          (lambda (&rest _)
            (when eat-side-window--managed
              (eat-char-mode)
              (eat-side-window-mode 1))))

(provide 'eat-side-window)
;;; eat-side-window.el ends here
