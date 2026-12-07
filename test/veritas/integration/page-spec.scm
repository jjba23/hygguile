;; hygguile - cozy and professional user-interfaces for everyone
;;
;; SPDX-License-Identifier: MIT
;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;
;; The unit specs answer for one component's shape; this one answers for the
;; page.  It composes the pieces a real page is made of -- a shell, a landmark,
;; a form, a table, a disclosure -- through the public
;; @code{(hygguile hygguile)} surface, serializes the result with the same
;; @code{sxml->xml} a page is written with, and checks the invariants that no
;; single component can keep on its own: one title, one top heading, one
;; landmark, ids that nobody else reuses, every label pointing at a field that
;; exists, and markup written so a browser reads it as HTML rather than as
;; swallowed text.
;;
;; The page is composed without the script bundle the framework recommends.
;; The bundle is JavaScript source by the time it reaches a document, and a
;; markup invariant read over it would be an invariant of a string literal in
;; that source -- so the bundle is rendered on its own and asked the one
;; question it can answer: that a page which loads it gets the scripts and the
;; token block it was promised.

(define-module (veritas integration page-spec)
  #:use-module (veritas veritas)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-13)
  #:use-module (hygguile hygguile)
  #:use-module (hygguile sxml)
  #:export (spec))

;; ====== The helpers a page-shaped assertion needs ======

(define (has? html needle)
  (and (string-contains html needle) #t))

(define (count-of html needle)
  "Count how many times NEEDLE appears in HTML."
  (let loop ((start 0) (found 0))
    (let ((hit (string-contains html needle start)))
      (if hit
          (loop (+ hit (string-length needle)) (+ found 1))
          found))))

(define (attr-values html name)
  "Every value of the attribute called NAME in HTML, in document order."
  (let ((needle (string-append name "=\"")))
    (let loop ((start 0) (values '()))
      (let ((hit (string-contains html needle start)))
        (if hit
            (let* ((from (+ hit (string-length needle)))
                   (to (string-index html #\" from)))
              (if to
                  (loop to (cons (substring html from to) values))
                  (reverse values)))
            (reverse values))))))

(define (duplicates xs)
  (fold (lambda (x acc)
          (if (member x acc) (adjoin x acc) acc))
        '()
        xs))

(define (render node)
  (call-with-output-string (lambda (port)
                             (sxml->xml node port))))

;; ====== The page ======

(define (page-main)
  (list (h1 "A page worth checking")
        (p (list "Server-rendered, accessible, and "
                 (strong "readable")
                 " in both themes. See "
                 (a "the docs" #:href "/docs?tab=api&theme=dark")
                 "."))
        (alert #:title "Heads up"
               #:body "Your session expires in ten minutes."
               #:variant 'warning)
        (form (list (input #:label "Your email:"
                           #:name "email"
                           #:type 'email
                           #:autocomplete "email"
                           #:required #t)
                    (input #:label "Password:"
                           #:name "password"
                           #:type 'password
                           #:help-text "At least twelve characters."
                           #:required #t))
              #:action "/subscribe"
              #:submit "Subscribe")
        (table (list (thead (list (tr (list (th "Plan" #:scope 'col)
                                            (th "Seats"
                                                #:scope 'col
                                                #:numeric #t)))))
                     (tbody (list (tr (list (td "Cozy")
                                            (td "3" #:numeric #t))))))
               #:caption "Plans")
        (details (p "Plain <details> and <summary>, from the browser.")
                 #:summary "Why so much native HTML?")))

(define (page)
  (list doctype-html
        `(html (@ (lang en))
               (head (title "hygguile integration page")
                     ,@(hygguile-recommended-meta)
                     (link (@ (rel stylesheet) (href "olive.min.css"))))
               (body (@ (class ,(mk-class '(bg-stone-100
                                            dark:bg-onyx-900
                                            font-sans))))
                     ,notification-tray
                     ,(with-footer #:main (page-main)
                                   #:footer (footer (p "MIT-licensed.")))))))

(define html (render (page)))

(define resources (render (hygguile-recommended-resources)))

;; ====== The page-wide invariants ======

(define page-suite
  (suite "A composed page"
         (test "a page is one document a browser can parse"
               (assert-equal #:name
                             "the doctype comes before everything else"
                             #:got (string-prefix? doctype-html html)
                             #:expect #t)
               (assert-equal #:name "the document declares its language"
                             #:got (has? html "<html lang=\"en\">")
                             #:expect #t)
               (assert-equal #:name "the document has one title"
                             #:got (count-of html "<title")
                             #:expect 1)
               (assert-equal #:name "and the title says what the page is"
                             #:got (has? html
                                         "<title>hygguile integration page</title>")
                             #:expect #t)
               (assert-equal #:name "a page has one top heading"
                             #:got (count-of html "<h1")
                             #:expect 1)
               (assert-equal #:name "a page has one main landmark"
                             #:got (count-of html "<main")
                             #:expect 1)
               (assert-equal #:name
                             "the landmark closes after the heading it holds"
                             #:got (and (has? html "</main>")
                                        (< (string-contains html "<h1")
                                           (string-contains html "</main>")))
                             #:expect #t))
         (test "the resources a page is told to load are the ones it gets"
               (assert-equal #:name "the design tokens are in the bundle"
                             #:got (has? resources "--hg-space-4: 1rem;")
                             #:expect #t)
               (assert-equal #:name
                             "the dark theme is in the same block"
                             #:got (has? resources "[data-theme=\"dark\"]")
                             #:expect #t)
               (assert-true (> (count-of resources "<script") 0)
                            #:name
                            "the enhancement scripts are in the bundle")
               (assert-equal #:name
                             "the stylesheet is linked, not inlined"
                             #:got (has? html "href=\"olive.min.css\"")
                             #:expect #t))
         (test "nothing on the page is reachable twice or not at all"
               (let ((ids (attr-values html "id")))
                 (assert-equal #:name "every id is used once"
                               #:got (duplicates ids)
                               #:expect '())
                 (assert-equal #:name
                               "every label points at a field that is there"
                               #:got (filter (lambda (target)
                                               (not (member target ids)))
                                             (attr-values html "for"))
                               #:expect '())
                 (assert-equal #:name "the email field is named for its label"
                               #:got (and (member "email" ids)
                                          (member "email"
                                                  (attr-values html "for"))
                                          #t)
                               #:expect #t)
                 (assert-equal #:name
                               "the hint a field carries is an id on the page"
                               #:got (and (member "password-help" ids) #t)
                               #:expect #t)))
         (test "structural markup is written so a browser reads it as html"
               (assert-equal #:name
                             "an element that is not void is closed, not shortened"
                             #:got (or (has? html "<div />")
                                       (has? html "<span />")
                                       (has? html "<main />"))
                             #:expect #f)
               (assert-equal #:name
                             "a void element is never given a closing tag"
                             #:got (or (has? html "</input>")
                                       (has? html "</hr>")
                                       (has? html "<link></link>"))
                             #:expect #f)
               (assert-equal #:name
                             "an attribute value is escaped so it stays one value"
                             #:got (has? html
                                         "href=\"/docs?tab=api&amp;theme=dark\"")
                             #:expect #t)
               (assert-equal #:name
                             "a table states its caption for assistive technology"
                             #:got (has? html "<caption")
                             #:expect #t)
               (assert-equal #:name "a header cell names its scope"
                             #:got (has? html "scope=\"col\"")
                             #:expect #t)
               (assert-equal #:name
                             "a disclosure is native details and summary"
                             #:got (and (has? html "<details")
                                        (has? html "<summary"))
                             #:expect #t))))

(define (spec)
  (veritas-run page-suite))
