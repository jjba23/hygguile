/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/

/* Data-grid enhancements: resizing a column with the pointer, and a
   select-all checkbox that knows about the rows it selects. Both are
   enhancements over a table that is already readable and already submits
   its selection. */

(function () {
  document.querySelectorAll<HTMLTableElement>('table[data-hg-resizable]').forEach((table) => {
    const cells = Array.from(table.querySelectorAll<HTMLTableCellElement>('thead th'))
    cells.forEach((cell) => {
      const handle = cell.querySelector<HTMLElement>('[data-hg-column-resizer]')
      if (!handle) return
      let startX = 0
      let startWidth = 0
      const width = (): number => cell.getBoundingClientRect().width
      const begin = (event: PointerEvent): void => {
        startX = event.clientX
        startWidth = width()
        table.style.tableLayout = 'fixed'
        handle.setPointerCapture?.(event.pointerId)
      }
      const move = (event: PointerEvent): void => {
        if (!startX) return
        const next = Math.max(48, startWidth + (event.clientX - startX))
        cell.style.width = next + 'px'
      }
      const end = (): void => { startX = 0 }
      handle.addEventListener('pointerdown', begin)
      handle.addEventListener('pointermove', move)
      handle.addEventListener('pointerup', end)
      handle.addEventListener('pointercancel', end)
    })
  })

  document.querySelectorAll<HTMLInputElement>('[data-hg-select-all]').forEach((control) => {
    const table = control.closest<HTMLTableElement>('table')
    if (!table) return
    const boxes = (): HTMLInputElement[] =>
      Array.from(table.querySelectorAll<HTMLInputElement>('tbody input[type="checkbox"]'))
    const sync = (): void => {
      const all = boxes()
      const checked = all.filter((box) => box.checked).length
      control.checked = all.length > 0 && checked === all.length
      control.indeterminate = checked > 0 && checked < all.length
    }
    control.addEventListener('change', () => {
      boxes().forEach((box) => { box.checked = control.checked })
      sync()
    })
    boxes().forEach((box) => box.addEventListener('change', sync))
    sync()
  })
})()
