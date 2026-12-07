import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="display-toggle"
// lockScroll : bloque le défilement de la page tant que l'élément est ouvert
// (menu mobile), pour que le texte ne défile plus derrière.
export default class extends Controller {
  static targets = ["toToggle"]
  static values = { lockScroll: Boolean }

  connect() {
    // Referme le menu avant que Turbo ne mette la page en cache (retour arrière).
    this.closeBeforeCache = () => {
      if (!this.lockScrollValue) return
      this.toToggleTarget.classList.add("d-none")
      this.unlockScroll()
    }
    document.addEventListener("turbo:before-cache", this.closeBeforeCache)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.closeBeforeCache)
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
