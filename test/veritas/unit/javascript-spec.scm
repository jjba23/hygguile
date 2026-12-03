;; hygguile - cozy and professional user-interfaces for everyone
;;
;; SPDX-License-Identifier: MIT
;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;;
;;; The browser scripts are TypeScript in `src/js' and JavaScript in
;;; `resources/js': the embedder reads the compiled files, and they are checked
;;; in so a checkout that never runs Maak still has every script the pages
;;; carry.  This spec compiles each source with the same esbuild call `maak js'
;;; makes and refuses a committed file that has drifted from it.
;;;
;;; It runs in the pinned shell, where esbuild is a build input:
;;;
;;;   maak test
;;;
;;;
;;; Code:

(define-module (veritas unit javascript-spec)
  #:use-module (veritas veritas)
  #:use-module (ice-9 format)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 popen)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-13)
  #:export (spec))

(define source-directory
  "src/js")

(define target-directory
  "resources/js")

(define (typescript-sources)
  "The TypeScript sources esbuild compiles, in directory order."
  (scandir source-directory
           (lambda (name)
             (and (string-suffix? ".ts" name)
                  (not (string-suffix? ".d.ts" name))))))

(define (compiled-source name)
  "The JavaScript esbuild makes of NAME, or #f when it fails."
  (let* ((port (open-pipe* OPEN_READ
                           "esbuild"
                           (string-append source-directory "/" name)
                           "--target=es2023"
                           "--tsconfig=tsconfig.build.json"
                           "--legal-comments=inline"
                           "--log-level=warning"))
         (output (get-string-all port))
         (status (close-pipe port)))
    (and (zero? status) output)))

(define (committed-output name)
  "The compiled file beside the other resources, or #f when it is missing."
  (let ((path (string-append target-directory "/"
                             (string-drop-right name 3) ".js")))
    (and (file-exists? path)
         (call-with-input-file path get-string-all))))

(define javascript-suite
  (suite "The browser scripts"
         (test "every compiled script is the build of its TypeScript source"
               (assert-true (pair? (typescript-sources))
                            #:name "there is at least one source in src/js")
               (for-each
                (lambda (name)
                  (let ((expected (compiled-source name))
                        (actual (committed-output name)))
                    (assert-true (and expected
                                      actual
                                      (string=? expected actual))
                                 #:name (format #f
                                                "~a.js is what `maak js' writes for ~a"
                                                (string-drop-right name 3)
                                                name))))
                (typescript-sources)))))

(define (spec)
  (veritas-run javascript-suite))
