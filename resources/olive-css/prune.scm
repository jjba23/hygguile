;;; hygguile - a cozy UI framework for Guile Scheme
;;;
;;; SPDX-License-Identifier: MIT
;;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;;
;;; Prune the Olive CSS stylesheet down to the classes the two pages this
;;; repository renders actually carry, and write the copy they link.
;;;
;;; `resources/css/olive.min.css' stays the framework's own file, whole: a
;;; project that uses hygguile copies it and serves its own optimized build of
;;; it, which is what a component library owes the pages it does not know about.
;;; What is pruned is the sheet the showcase and the onboarding example read --
;;; the copy `render-pages' puts beside them -- so the two pages that demonstrate
;;; hygguile do not carry nine megabytes to show a few hundred rules.
;;;
;;; The prune reads the built pages, not the source that writes them. A class
;;; can be bound to a variable, built with `format' or added by a script, and a
;;; scan of `src' sees none of those: the page in `dist' is the only statement
;;; of which classes a reader's browser is actually handed.
;;;
;;; `maak render-pages' renders the pages and then runs this, inside the pinned
;;; shell:
;;;
;;;   guile -L ./src resources/olive-css/prune.scm
;;;
;;; The scan reads `dist' in the `html' and `js' modes: the class attributes of
;;; the markup and the names the inline enhancement scripts add at run time.
;;;
;;;
;;; Code:

(use-modules (ice-9 format)
             (ice-9 ftw)
             (ice-9 regex)
             (ice-9 textual-ports)
             (srfi srfi-1)
             (srfi srfi-13)
             (olive-css tree-shaking))

;;; The complete framework stylesheet, as `maak olive-css' fetched it.
(define full-stylesheet
  "resources/css/olive.min.css")

;;; The directory the pages were rendered into.
(define artifact-directory
  "dist")

;;; The copy the showcase and the example read, and the file it is written to.
(define page-stylesheet
  "dist/olive.min.css")

;;; The steps a colour swatch steps through. `resources/js/color-show.js'
;;; rewrites the `bg-<colour>-<step>' class of the tile it is given, so every
;;; step of a colour the page shows is used, not only the one in the markup.
(define shade-steps
  '("100" "300" "500" "700" "900"))

(define shade-regexp
  (make-regexp "^bg-(.+)-([0-9]+)$"))

(define (other-shades class)
  "The `bg-<colour>-<step>' classes of the colour CLASS names, or '().

CLASS is written the way the markup writes it, e.g. \"bg-olive-500\".  A name
that is not a colour step, or a step the framework does not generate, adds
nothing."
  (let ((matched (regexp-exec shade-regexp class)))
    (if (and matched
             (member (match:substring matched 2) shade-steps))
        (let ((colour (match:substring matched 1)))
          (map (lambda (step)
                 (string-append "bg-" colour "-" step)) shade-steps))
        '())))

(define (built-pages)
  "The HTML files the render left in ARTIFACT-DIRECTORY."
  (if (file-exists? artifact-directory)
      (scandir artifact-directory
               (lambda (name)
                 (string-suffix? ".html" name)))
      '()))

;; A prune with no page to read would keep only the classless rules and paint
;; an unstyled page, so it fails rather than writing a sheet nobody can use.
(unless (pair? (built-pages))
  (format (current-error-port)
   "olive-css: no built pages under ~a; run `maak render-pages' first~%"
   artifact-directory)
  (exit 1))

(define (scanned-classes)
  "The classes the built pages carry, escaped as CSS spells them."
  (parameterize ((scan-mode '(html js)))
    (scan-used-classes artifact-directory)))

(define classes
  (scanned-classes))

;; The shades a swatch steps through are not in the markup, so they are named
;; here and added to the scan's own list.
(define stepped-shades
  (append-map other-shades
              (map unescape-class-name classes)))

(define used-classes
  (delete-duplicates (append classes
                             (map escape-class-name stepped-shades))))

(define (defines-class? sheet class)
  "True when SHEET selects on CLASS, in a rule or in a state of one."
  (let loop
    ((from 0))
    (let ((at (string-contains sheet
                               (string-append "." class) from)))
      (cond
        ((not at)
         #f)
        ((let ((after (+ at 1
                         (string-length class))))
           (or (>= after
                   (string-length sheet))
               (memv (string-ref sheet after)
                     '(#\{ #\:
                       #\,
                       #\space
                       #\newline
                       #\tab
                       #\>
                       #\~))))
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
  (let ((sheet (string-append (call-with-input-file page-stylesheet
                                get-string-all)
                              (companion-sheets))))
    (remove (lambda (class)
              (defines-class? sheet class)) classes)))

(define (without-opacity-step class)
  "CLASS without the `/<step>' it carries, or CLASS itself when it has none."
  (let ((slash (string-rindex class #\/)))
    (cond
      ((not slash)
       class)
      ((and (> slash 0)
            (char=? (string-ref class
                                (- slash 1)) #\\))
       (substring class 0
                  (- slash 1)))
      (else (substring class 0 slash)))))

(define (unsupported-steps classes)
  "The names in CLASSES that ask for an opacity step the release does not make."
  (let ((sheet (call-with-input-file full-stylesheet
                 get-string-all)))
    (filter (lambda (class)
              (and (string-index class #\/)
                   (defines-class? sheet
                                   (without-opacity-step class))
                   (not (defines-class? sheet class)))) classes)))

(define result
  (parameterize ((artifact-path artifact-directory)
                 (scan-mode '(html js))
                 (preserved-classes stepped-shades)
                 (base-stylesheet-path full-stylesheet)
                 (output-css-target page-stylesheet))
    (tree-shake)))

(define (dropped-classes classes)
  "The names in CLASSES the complete Olive sheet defines and the pruned one
does not: a utility the page asked for that the prune lost.  A name a companion
sheet defines is left alone, because that sheet is inlined whole and the class
paints either way."
  (let ((full (call-with-input-file full-stylesheet
                get-string-all))
        (pruned (call-with-input-file page-stylesheet
                  get-string-all))
        (companions (companion-sheets)))
    (filter (lambda (class)
              (and (defines-class? full class)
                   (not (defines-class? pruned class))
                   (not (defines-class? companions class)))) classes)))

(format #t
        "olive-css: ~a classes, ~a -> ~a bytes in ~a~%"
        (assoc-ref result
                   'used-classes)
        (assoc-ref result
                   'input-bytes)
        (assoc-ref result
                   'output-bytes)
        (assoc-ref result
                   'destination))

(define steps
  (unsupported-steps used-classes))

(format #t
 "olive-css: ~a name(s) no stylesheet defines (hooks, icons, markup)~%"
 (length (lset-difference string=?
                          (undefined-classes used-classes) steps)))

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

;; A class the page uses that the complete sheet defines is a utility the
;; browser was meant to have; dropping it is the visual regression this whole
;; step exists to prevent, so the build stops instead of shipping it.
(define dropped
  (dropped-classes used-classes))

(unless (null? dropped)
  (format (current-error-port)
          "olive-css: ~a class(es) the pages use were pruned away: ~a~%"
          (length dropped)
          (string-join (sort dropped string<?) " "))
  (exit 1))
