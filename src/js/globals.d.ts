/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/

/* The globals a hygguile page calls from its own markup. A function the page
   reaches from an inline handler is declared at the top level of its script,
   which is a global; these are the ones a script assigns to `window` instead,
   because a component writes the call and the page never names the script. */

interface HygguileToastOptions {
  title?: string
  body?: string
  variant?: 'danger'
  duration?: number
}

interface Window {
  hygguileToggleDensity: () => void
  hygguileDismissToast: (button: Element | null) => void
  hygguileToast: (options?: HygguileToastOptions) => HTMLElement | null
  hygguileSortTray: (button: HTMLButtonElement, mode: string) => void
  hygguileToggleTray: (open: boolean, selector: string) => void
}
