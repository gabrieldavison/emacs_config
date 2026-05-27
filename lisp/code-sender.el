;;; code-sender.el --- Send code snippets to URL -*- lexical-binding: t -*-

;; Author: Gabriel
;; Keywords: tools
;; Version: 1.0.0
;; Package-Requires: ((emacs "25.1") (request "0.3.0"))

;;; Commentary:
;; This mode allows you to send highlighted text to a specified URL using a hotkey.
;; 
;; Installation with use-package:
;;
;; (use-package code-sender
;;   :ensure t
;;   :init
;;   (unless (package-installed-p 'request)
;;     (package-refresh-contents)
;;     (package-install 'request))
;;   :custom
;;   (code-sender-target-url "http://localhost:8080/mutators")
;;   :bind (:map code-sender-mode-map
;;               ("C-c C-s" . code-sender-send-region)
;;               ("C-c C-e" . code-sender-eval-buffer)))

;;; Code:

(eval-when-compile
  (require 'cl-lib))

(require 'package)
(unless (package-installed-p 'request)
  (package-refresh-contents)
  (package-install 'request))

(require 'request)

(defgroup code-sender nil
  "Customization group for code-sender mode."
  :group 'tools)

(defcustom code-sender-target-url "http://localhost:8080/mutators"
  "Target URL where code snippets will be sent."
  :type 'string
  :group 'code-sender)

(defun code-sender-send-region (begin end)
  "Send the region between BEGIN and END to the configured URL."
  (interactive "r")
  (let ((text (buffer-substring-no-properties begin end)))
    (request
     code-sender-target-url
     :type "POST"
     :headers '(("Content-Type" . "application/json"))
     :data text
     :parser 'json-read
     :success (cl-function
              (lambda (&key response &allow-other-keys)
                (message "Text sent successfully!")))
     :error (cl-function
            (lambda (&key error-thrown response &allow-other-keys)
              (message "Error sending text: %S\nStatus: %s\nData: %s" 
                       error-thrown
                       (request-response-status-code response)
                       (request-response-data response)))))))

(defun code-sender-eval-buffer ()
  "Evaluate the current buffer and send it to the configured URL."
  (interactive)
  (code-sender-send-region (point-min) (point-max)))

(defvar code-sender-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "C-c C-s") #'code-sender-send-region)
    (define-key map (kbd "C-c C-e") #'code-sender-eval-buffer)
    map)
  "Keymap for `code-sender-mode'.")

;;;###autoload
(define-minor-mode code-sender-mode
  "Minor mode for sending text to a URL."
  :lighter " CodeSender"
  :keymap code-sender-mode-map)

(provide 'code-sender)

;;; code-sender.el ends here
