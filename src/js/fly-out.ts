/*!
  hygguile - cozy and professional user-interfaces for everyone

  SPDX-License-Identifier: MIT
  Copyright © Josep Bigorra <jjbigorra@gmail.com>
*/

const closeMenu = (button: HTMLElement, menu: HTMLElement): void => {
  button.setAttribute('aria-expanded', 'false')
  menu.hidden = true
}

const openMenu = (button: HTMLElement, menu: HTMLElement): void => {
  button.setAttribute('aria-expanded', 'true')
  menu.hidden = false
}

const closeAllOpenMenus = (): void => {
  const menuContainers = document.querySelectorAll<HTMLElement>('.flyout-menu-container')
  menuContainers.forEach(menuContainer => {
    const menuButton = menuContainer.querySelector<HTMLElement>('.flyout-submenu-button')
    if (menuButton) {
      const isExpanded = menuButton.getAttribute('aria-expanded') === 'true'
      if (isExpanded) {
        menuButton.click()
      }
    }
  })
}

const HOVER_DELAY = 2000

document.addEventListener('DOMContentLoaded', () => {
  const menuContainers = document.querySelectorAll<HTMLElement>('.flyout-menu-container')

  menuContainers.forEach(menuContainer => {
    let hoverTimer: ReturnType<typeof setTimeout> | undefined
    menuContainer.addEventListener('mouseenter', () => {
      hoverTimer = setTimeout(() => {
        const menuButton = menuContainer.querySelector<HTMLElement>('.flyout-submenu-button')
        if (menuButton) {
          const isExpanded = menuButton.getAttribute('aria-expanded') === 'true'

          if (!isExpanded) {
            closeAllOpenMenus()
            menuButton.click()
          }
        }
      }, HOVER_DELAY)
    })

    menuContainer.addEventListener('mouseleave', () => {
      clearTimeout(hoverTimer)
    })
  })

  menuContainers.forEach(menuContainer => {
    const menuButton = menuContainer.querySelector<HTMLElement>('.flyout-submenu-button')
    const dropdownMenu = menuContainer.querySelector<HTMLElement>('.flyout-submenu')

    if (!menuButton || !dropdownMenu) {
      return
    }

    const menuItems = Array.from(dropdownMenu.querySelectorAll<HTMLElement>('a[href], button:not([disabled])'))
    const firstMenuItem = menuItems[0]
    const lastMenuItem = menuItems[menuItems.length - 1]

    menuButton.addEventListener('click', (event: MouseEvent) => {
      event.preventDefault()
      const isExpanded = menuButton.getAttribute('aria-expanded') === 'true'
      if (isExpanded) {
        closeMenu(menuButton, dropdownMenu)
      } else {
        closeAllOpenMenus()
        openMenu(menuButton, dropdownMenu)
      }
    })

    menuButton.addEventListener('keydown', (event: KeyboardEvent) => {
      if (event.key === 'ArrowDown') {
        event.preventDefault()
        openMenu(menuButton, dropdownMenu)
        if (firstMenuItem) {
          firstMenuItem.focus()
        }
      } else if (event.key === 'Escape') {
        closeMenu(menuButton, dropdownMenu)
        menuButton.focus()
      }
    })

    dropdownMenu.addEventListener('keydown', (event: KeyboardEvent) => {
      const { key } = event
      const activeElement = document.activeElement

      if (key === 'Escape') {
        closeMenu(menuButton, dropdownMenu)
        menuButton.focus()
        return
      }

      if (key === 'ArrowUp') {
        event.preventDefault()
        if (activeElement === firstMenuItem) {
          lastMenuItem.focus()
        } else {
          const currentIndex = menuItems.indexOf(activeElement as HTMLElement)
          if (currentIndex > 0) {
            menuItems[currentIndex - 1].focus()
          }
        }
      } else if (key === 'ArrowDown') {
        event.preventDefault()
        if (activeElement === lastMenuItem) {
          firstMenuItem.focus()
        } else {
          const currentIndex = menuItems.indexOf(activeElement as HTMLElement)
          if (currentIndex < menuItems.length - 1) {
            menuItems[currentIndex + 1].focus()
          }
        }
      }
    })
  })
})
