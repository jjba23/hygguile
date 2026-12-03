/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/

function hygguileCopyPreInnerText(elementId: string): void {
  const id = elementId + '-pre'
  console.log('copying inner text of element: ' + id)

  const el = document.getElementById(id)
  if (!el || !navigator.clipboard) return

  void navigator.clipboard.writeText(el.innerText)

  console.log(el.innerText)
}
