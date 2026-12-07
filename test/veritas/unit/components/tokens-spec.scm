;; hygguile - cozy and professional user-interfaces for everyone
;;
;; SPDX-License-Identifier: MIT
;; Copyright © Josep Bigorra <jjbigorra@gmail.com>

;;; Commentary:
;;
;; The token tables are the seam a component asks for a decision through
;; instead of for a literal, so what is checked here is the promise the seam
;; makes: a name resolves to the value Olive's own utility sets, a colour
;; answers per theme, a misspelt name is an error rather than a silent #f,
;; and the stylesheet the page loads publishes every one of them.

(define-module (veritas unit components tokens-spec)
  #:use-module (veritas veritas)
  #:use-module (hygguile components tokens)
  #:use-module (hygguile sxml)
  #:export (spec))

(define (render node)
  (call-with-output-string (lambda (port)
                             (sxml->xml node port))))

(define (has? html needle)
  (and (string-contains html needle) #t))

(define tokens-suite
  (suite "Design tokens"
         (test "a name answers with the value the utility class sets"
               (assert-equal #:name "p-4 is one rem of spacing"
                             #:got (token-value 'space 4)
                             #:expect "1rem")
               (assert-equal #:name "p-0 is no spacing at all"
                             #:got (token-value 'space 0)
                             #:expect "0")
               (assert-equal #:name "rounded-lg is the radius it stands for"
                             #:got (token-value 'radius 'lg)
                             #:expect "0.8rem")
               (assert-equal #:name "a duration is a duration"
                             #:got (token-value 'motion 'fast)
                             #:expect "120ms")
               (assert-equal #:name "a layer is a number a page can compare"
                             #:got (token-value 'z 'modal)
                             #:expect "64"))
         (test "a colour answers per theme, and the page picks one"
               (assert-equal #:name "the ink is dark on a light page"
                             #:got (token-value 'color 'ink)
                             #:expect "#1c1917")
               (assert-equal #:name "the same token is light on a dark page"
                             #:got (token-value 'color 'ink #:theme 'dark)
                             #:expect "#ededee")
               (assert-equal #:name "a colour the table does not know is an error"
                             #:got (catch #t
                                     (lambda ()
                                       (token-value 'color 'chartreuse))
                                     (lambda (key . args) 'raised))
                             #:expect 'raised)
               (assert-equal #:name "a group the table does not know is an error"
                             #:got (catch #t
                                     (lambda ()
                                       (token-value 'font 'serif))
                                     (lambda (key . args) 'raised))
                             #:expect 'raised))
         (test "a misspelt token surfaces on the first render"
               (assert-error (lambda ()
                               (token-value 'space 7))
                             #:name "there is no seventh step on the ladder")
               (assert-error (lambda ()
                               (token-value 'radius 'huge))
                             #:name "there is no huge radius")
               (assert-error (lambda ()
                               (token-declarations '((space 4)
                                                     (space 7))))
                             #:name
                             "a declaration list is checked as a whole"))
         (test "a token is named the way a page overrides it"
               (assert-equal #:name "a scale token carries its group"
                             #:got (token-name 'space 4)
                             #:expect "--hg-space-4")
               (assert-equal #:name
                             "a themed colour carries the theme it is for"
                             #:got (token-name 'color 'ink #:theme 'dark)
                             #:expect "--hg-color-ink-dark")
               (assert-equal #:name
                             "an unthemed colour still has a name"
                             #:got (token-name 'color 'ink)
                             #:expect "--hg-color-ink")
               (assert-equal #:name "an unknown group has no name"
                             #:got (token-name 'font 'serif)
                             #:expect #f))
         (test "declarations are what mk-style takes"
               (assert-equal #:name "the pairs line up with the tokens"
                             #:got (token-declarations '((space 4)
                                                         (radius lg)))
                             #:expect '(("--hg-space-4" . "1rem")
                                        ("--hg-radius-lg" . "0.8rem")))
               (assert-equal #:name "a themed declaration reads the theme"
                             #:got (token-declarations '((color ink))
                                                       #:theme 'dark)
                             #:expect '(("--hg-color-ink-dark" . "#ededee"))))
         (test "density is a mode a page can ask for"
               (assert-equal #:name "the framework's own look is comfortable"
                             #:got (density-value 'comfortable)
                             #:expect "1")
               (assert-equal #:name "compact tightens without shrinking the type"
                             #:got (density-value 'compact)
                             #:expect "0.8")
               (assert-equal #:name "a mode nobody defined is comfortable"
                             #:got (density-value 'cavernous)
                             #:expect "1"))
         (test "the block a page loads publishes every token"
               (let ((css (render (design-tokens-css))))
                 (assert-equal #:name "the light theme is on the root"
                               #:got (has? css ":root {\n")
                               #:expect #t)
                 (assert-equal #:name "the spacing ladder is published"
                               #:got (has? css "--hg-space-4: 1rem;")
                               #:expect #t)
                 (assert-equal #:name "the density scale is published"
                               #:got (has? css "--hg-density-scale: 1;")
                               #:expect #t)
                 (assert-equal #:name "the dark theme is a block of its own"
                               #:got (has? css "[data-theme=\"dark\"] {")
                               #:expect #t)
                 (assert-equal #:name "both inks exist in one stylesheet"
                               #:got (and (has? css
                                                "--hg-color-ink-light: #1c1917;")
                                          (has? css
                                                "--hg-color-ink-dark: #ededee;"))
                               #:expect #t)
                 (assert-equal #:name
                               "a reader who asked for less motion gets none"
                               #:got (and (has? css
                                                "@media (prefers-reduced-motion: reduce)")
                                          (has? css
                                                "--hg-motion-slower: 0ms;"))
                               #:expect #t)))))

(define (spec)
  (veritas-run tokens-suite))
