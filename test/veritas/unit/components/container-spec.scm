;; hygguile - cozy and professional user-interfaces for everyone
;;
;; SPDX-License-Identifier: MIT
;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

(define-module (veritas unit components container-spec)
  #:use-module (veritas veritas)
  #:use-module (hygguile components container)
  #:use-module (hygguile sxml)
  #:export (spec))

(define (render node)
  (call-with-output-string (lambda (port)
                             (sxml->xml node port))))

(define (has? html needle)
  (and (string-contains html needle) #t))

(define container-suite
  (suite "Containers"
         (test "a page with a footer is a landmark and a tail"
               (let ((html (render (with-footer #:main '((p "Body"))
                                                #:footer '(footer "Tail")))))
                 (assert-equal #:name
                               "the wrapper fills the viewport as a column"
                               #:got (has? html "min-h-screen")
                               #:expect #t)
                 (assert-equal #:name
                               "the content sits in a real main landmark"
                               #:got (has? html "<main")
                               #:expect #t)
                 (assert-equal #:name
                               "the footer comes after the landmark closes"
                               #:got (and (has? html "</main>")
                                          (< (string-contains html "</main>")
                                             (string-contains html "<footer")))
                               #:expect #t)))
         (test "a rule is a void element"
               (let ((html (render (hr))))
                 (assert-equal #:name "a rule is drawn"
                               #:got (has? html "<hr")
                               #:expect #t)
                 (assert-equal #:name
                               "a rule is never written as an open and close pair"
                               #:got (has? html "</hr>")
                               #:expect #f)))
         (test "a footer wears the classes it is given"
               (let ((html (render (footer "Tail"
                                           #:background '(bg-stone-100)))))
                 (assert-equal #:name "the background asked for is the one set"
                               #:got (has? html "bg-stone-100")
                               #:expect #t)
                 (assert-equal #:name "the default shadow survives an override"
                               #:got (has? html "shadow-xl")
                               #:expect #t)))
         (test "a row lays out across and a column down"
               (assert-equal #:name "a row is a row"
                             #:got (has? (render (row '((div "a"))))
                                         "flex-row")
                             #:expect #t)
               (assert-equal #:name "a column is a column"
                             #:got (has? (render (col '((div "a"))))
                                         "flex-col")
                             #:expect #t)
               (assert-equal #:name "the gap asked for is the gap set"
                             #:got (has? (render (row '((div "a"))
                                                 #:gap '(gap-4)))
                                         "gap-4")
                             #:expect #t)
               (assert-equal #:name
                             "a gap asked for replaces the default rather than joining it"
                             #:got (has? (render (row '((div "a"))
                                                 #:gap '(gap-4)))
                                         "gap-6")
                             #:expect #f))
         (test "a description list keeps terms and descriptions paired"
               (let ((html (render (dl (list (dt "Framework")
                                             (dd "Hygguile"))))))
                 (assert-equal #:name "the list is a list"
                               #:got (has? html "<dl")
                               #:expect #t)
                 (assert-equal #:name "the term is a term"
                               #:got (has? html "<dt")
                               #:expect #t)
                 (assert-equal #:name "the description is a description"
                               #:got (has? html "<dd")
                               #:expect #t)
                 (assert-equal #:name
                               "the term is closed before the description opens"
                               #:got (and (has? html "</dt>")
                                          (< (string-contains html "</dt>")
                                             (string-contains html "<dd")))
                               #:expect #t)))
         (test "a noscript fallback"
               (assert-equal #:name "the fallback is a noscript element"
                             #:got (has? (render (noscript "No scripts here"))
                                         "<noscript")
                             #:expect #t)
               (assert-equal #:name "with no classes there is no class attribute"
                             #:got (has? (render (noscript "x"))
                                         "<noscript class")
                             #:expect #f)
               (assert-equal #:name "a class asked for is worn"
                             #:got (has? (render (noscript "x"
                                                 #:classes '(hg-no-js)))
                                         "hg-no-js")
                             #:expect #t))
         (test "a gradient carries the direction and the stops"
               (let ((html (render (linear-gradient "Text"
                                                    #:direction 'right
                                                    #:steps '("#ff0000"
                                                              "#0000ff")))))
                 (assert-equal #:name "the gradient runs the way it was told"
                               #:got (has? html "linear-gradient(to right,")
                               #:expect #t)
                 (assert-equal #:name "every stop is in the gradient"
                               #:got (has? html "#ff0000, #0000ff")
                               #:expect #t)
                 (assert-equal #:name "the first stop is the fallback colour"
                               #:got (has? html "background-color: #ff0000")
                               #:expect #t)))))

(define (spec)
  (veritas-run container-suite))
