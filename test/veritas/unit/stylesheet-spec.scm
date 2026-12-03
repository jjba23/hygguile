;; hygguile - a cozy UI framework for Guile Scheme
;;;
;;; SPDX-License-Identifier: MIT
;;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;;
;;; The stylesheet the showcase and the example read, and whether it is the
;;; pruned one.
;;;
;;; `resources/css/olive.showcase.min.css' is generated: `maak render-pages'
;;; renders the two pages into `dist', prunes the release stylesheet to the
;;; classes those pages actually carry, and copies the result here.  The
;;; pruner reads the built pages rather than the source that writes them,
;;; because a class can be bound to a variable, built with `format' or added by
;;; a script.  The framework's own `resources/css/olive.min.css' stays whole --
;;; a project that uses hygguile copies that one and serves its own optimized
;;; build of it -- so what this holds is the demo's copy: a file that is checked
;;; in, and can therefore be forgotten.
;;;
;;;
;;; Code:

(define-module (veritas unit stylesheet-spec)
  #:use-module (veritas veritas)
  #:use-module (ice-9 textual-ports)
  #:use-module (srfi srfi-13)
  #:export (spec))

(define showcase-sheet
  "resources/css/olive.showcase.min.css")

(define framework-sheet
  "resources/css/olive.min.css")

(define sheet
  (call-with-input-file showcase-sheet
    get-string-all))

(define (defines-class? class)
  (if (or (string-contains sheet (string-append "." class "{"))
          (string-contains sheet (string-append "." class ":")))
      #t
      #f))

(define stylesheet-suite
  (suite "The stylesheet the pages read"
         (test "the demo's copy is pruned, and the framework's is not"
               (assert-true (< (string-length sheet) 200000)
                            #:name "the pages wait for kilobytes, not megabytes")
               (assert-true (> (string-length sheet) 1000)
                            #:name "and it is a stylesheet, not an empty file")
               (assert-true (file-exists? framework-sheet)
                            #:name "the file a project copies is still there"))
         (test "it answers for the classes the components are written with"
               (assert-true (defines-class? "flex")
                            #:name "the layout a component is built with")
               (assert-true (defines-class? "text-md")
                            #:name "and the type it is set in"))
         (test "it keeps the shades a colour swatch steps through"
               ;; The markup names `bg-olive-500' and the script rewrites it
               ;; to the next shade, so the pruner has to add the steps the
               ;; page never writes.
               (assert-true (defines-class? "bg-olive-700")
                            #:name "the next shade of a swatch is there"))))

(define (spec)
  (veritas-run stylesheet-suite))
