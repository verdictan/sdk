(defpackage :verdictan
  (:use :cl)
  (:export :make-client :request :agents :gateways :teams :policies :models :chat :responses))
(in-package :verdictan)

(sb-alien:load-shared-object
 (or (sb-ext:posix-getenv "VERDICTAN_HTTP_LIBRARY") "libverdictan_http.so"))

(defstruct (client (:constructor make-client (base token)) (:print-object
             (lambda (obj stream) (print-unreadable-object (obj stream :type t)))))
  base token)

(sb-alien:define-alien-routine ("vd_exchange" exchange) sb-alien:int
  (base sb-alien:c-string) (token sb-alien:c-string)
  (method sb-alien:c-string) (path sb-alien:c-string)
  (body sb-alien:c-string)
  (data (* (* sb-alien:unsigned-char)))
  (size sb-alien:unsigned-long :out))

(sb-alien:define-alien-routine ("vd_release" release-body) sb-alien:void
  (data (* sb-alien:unsigned-char)))

(defun request (client method path &optional body)
  (sb-alien:with-alien ((data (* sb-alien:unsigned-char)))
    (multiple-value-bind (status size)
      (exchange (client-base client) (client-token client) method path body (sb-alien:addr data))
    (unwind-protect
         (progn
           (when (minusp status) (error "Verdictan request failed (~D)" status))
           (let ((bytes (make-array size :element-type '(unsigned-byte 8))))
             (dotimes (i size) (setf (aref bytes i) (sb-alien:deref data i)))
             (values status (sb-ext:octets-to-string bytes :external-format :utf-8))))
      (release-body data)))))

(defun agents (api) (request api "GET" "agents"))
(defun gateways (api) (request api "GET" "gateways"))
(defun teams (api) (request api "GET" "teams"))
(defun policies (api) (request api "GET" "policies"))
(defun models (api) (request api "GET" "models"))
(defun chat (api body) (request api "POST" "chat/completions" body))
(defun responses (api body) (request api "POST" "responses" body))
