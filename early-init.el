;;; early-init.el --- Early initialization for Emacs GUI frame  -*- lexical-binding: t; -*-

;; Set undecorated before the initial GUI frame is created/mapped so the
;; X11 toolkit sets _MOTIF_WM_HINTS before the window is mapped.
(add-to-list 'initial-frame-alist '(undecorated . t))
(add-to-list 'default-frame-alist '(undecorated . t))

;;; early-init.el ends here
