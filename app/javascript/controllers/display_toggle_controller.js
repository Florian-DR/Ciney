import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="display-toggle"
// lockScroll : bloque le défilement de la page tant que l'élément est ouvert
// (menu mobile), pour que le texte ne défile plus derrière.
export default class extends Controller {
  static targets = ["toToggle"]
  static values = { lockScroll: Boolean }

  connect() {
    this.closeMenu = () => {
      if (!this.lockScrollValue) return
      this.toToggleTarget.classList.add("d-none")
      this.unlockScroll()
    }
    document.addEventListener("turbo:before-cache", this.closeMenu)

    // Referme aussi le menu lorsque le CSS masque sa barre de navigation.
    this.navObserver = new ResizeObserver(() => {
      if (this.element.getClientRects().length === 0) this.closeMenu()
    })
    this.navObserver.observe(this.element)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.closeMenu)
    this.navObserver.disconnect()
    this.unlockScroll()
  }

  toggleDisplay(event) {
    event?.preventDefault()
    const hidden = this.toToggleTarget.classList.toggle("d-none")

    if (!this.lockScrollValue) return
    hidden ? this.unlockScroll() : this.lockScroll()
  }

  lockScroll() {
    document.documentElement.classList.add("scroll-locked")
  }

  unlockScroll() {
    document.documentElement.classList.remove("scroll-locked")
  }
}
