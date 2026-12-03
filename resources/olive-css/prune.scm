;;; hygguile - a cozy UI framework for Guile Scheme
;;;
;;; SPDX-License-Identifier: MIT
;;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;;
;;; Prune the Olive CSS stylesheet down to the classes the two pages this
;;; repository renders name, and write the copy they link.
;;;
;;; `resources/css/olive.min.css' stays the framework's own file, whole: a
;;; project that uses hygguile copies it and serves its own optimized build of
;;; it, which is what a component library owes the pages it does not know about.
;;; What is pruned is the sheet the showcase and the onboarding example read --
;;; the copy `render-pages' puts beside them -- so the two pages that demonstrate
;;; hygguile do not carry four megabytes to show a few hundred rules.
;;;
;;; `maak olive-css' fetches the release stylesheet and then runs this, inside
;;; the pinned shell:
;;;
;;;   guile -L ./src resources/olive-css/prune.scm
;;;
;;; The scan reads `src', `showcase' and `examples': the components write their
;;; classes in SXML and hand them to `mk-class' as quoted lists, which the
;;; `scheme' mode follows.
;;;
;;;
;;; Code:

(use-modules (ice-9 format)
             (ice-9 ftw)
             (ice-9 textual-ports)
             (srfi srfi-1)
             (srfi srfi-13)
             (olive-css tree-shaking))

;;; The stylesheet the Olive CSS release ships, as `maak olive-css' fetched it.
(define shipped-stylesheet
  "/tmp/hygguile.olive.full.css")

;;; The copy the showcase and the example read, and the file it is written to.
(define showcase-stylesheet
  "resources/css/olive.showcase.min.css")

;;; The directories the two pages are rendered from.
(define scan-directories
  '("src" "showcase" "examples"))

(define (scanned-classes)
  "The classes the components and the pages name, escaped as CSS spells them."
  (delete-duplicates (append-map (lambda (directory)
                                   (parameterize ((scan-mode 'scheme))
                                     (scan-used-classes directory)))
                                 scan-directories)))

(define (defines-class? sheet class)
  "True when SHEET selects on CLASS, in a rule or in a state of one."
  (let loop
    ((from 0))
    (let ((at (string-contains sheet (string-append "." class) from)))
      (cond
        ((not at)
         #f)
        ((let ((after (+ at 1 (string-length class))))
           (or (>= after (string-length sheet))
               (memv (string-ref sheet after)
                     '(#\{ #\: #\, #\space #\newline #\tab #\> #\~))))
         #t)
        (else (loop (+ at 1)))))))

(define (companion-sheets)
  "The sheets the components carry beside Olive's, as one string."
  (apply string-append
         (map (lambda (name)
                (call-with-input-file (string-append "resources/css/" name)
                  get-string-all))
              '("hygguile-extras.css" "fly-out.css" "no-js.css"))))

(define (undefined-classes classes)
  "The names in CLASSES that neither Olive's pruned sheet nor a companion
stylesheet defines."
  (let ((sheet (string-append (call-with-input-file showcase-stylesheet
                                get-string-all)
                              (companion-sheets))))
    (remove (lambda (class)
              (defines-class? sheet class))
            classes)))

(define (without-opacity-step class)
  "CLASS without the `/<step>' it carries, or CLASS itself when it has none."
  (let ((slash (string-rindex class #\/)))
    (cond
      ((not slash)
       class)
      ((and (> slash 0)
            (char=? (string-ref class (- slash 1)) #\\))
       (substring class 0 (- slash 1)))
      (else (substring class 0 slash)))))

(define (unsupported-steps classes)
  "The names in CLASSES that ask for an opacity step the release does not make."
  (let ((sheet (call-with-input-file shipped-stylesheet
                 get-string-all)))
    (filter (lambda (class)
              (and (string-index class #\/)
                   (defines-class? sheet (without-opacity-step class))
                   (not (defines-class? sheet class))))
            classes)))

(define classes (scanned-classes))

(define result
  (parameterize ((artifact-path "resources")
                 (scan-mode 'manifest)
                 (preserved-classes (map unescape-class-name classes))
                 (base-stylesheet-path shipped-stylesheet)
                 (output-css-target showcase-stylesheet))
    (tree-shake)))

(format #t "olive-css: ~a classes, ~a -> ~a bytes in ~a~%"
        (assoc-ref result 'used-classes)
        (assoc-ref result 'input-bytes)
        (assoc-ref result 'output-bytes)
        (assoc-ref result 'destination))

(define steps (unsupported-steps classes))

(format #t "olive-css: ~a name(s) no stylesheet defines (hooks, icons, markup)~%"
        (length (lset-difference string=? (undefined-classes classes) steps)))

;; A class that asks for a step the framework does not generate paints nothing,
;; so the build says which one and fails; the sheet is written either way.
(unless (null? steps)
  (format (current-error-port)
          "olive-css: ~a class(es) ask for an opacity step no stylesheet has: ~a~%"
          (length steps)
          (string-join (sort steps string<?) " "))
  (format (current-error-port)
          "olive-css: the steps are 1, 5, 10, 25, 50, 75, 90 and 95~%")
  (exit 1))
