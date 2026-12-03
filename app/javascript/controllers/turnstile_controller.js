import { Controller } from "@hotwired/stimulus"

// Explicit rendering keeps Turnstile working when Turbo replaces the form.
export default class extends Controller {
  static values = {
    siteKey: String,
    action: String,
  }

  connect() {
    this.waitForTurnstile()
  }

  disconnect() {
    window.clearTimeout(this.retryTimer)

    if (this.widgetId !== undefined && window.turnstile) {
      window.turnstile.remove(this.widgetId)
    }
    this.widgetId = undefined
  }

  waitForTurnstile(attempt = 0) {
    if (window.turnstile?.render) {
      const size = this.element.clientWidth < 300 ? "compact" : "flexible"
      // Langue du widget = langue de la page (<html lang="fr-BE" | "nl" | "en">).
      const language = (document.documentElement.lang || "fr").slice(0, 2)
      this.widgetId = window.turnstile.render(this.element, {
        sitekey: this.siteKeyValue,
        action: this.actionValue,
        theme: "light",
        size,
        language,
      })
      return
    }

    if (attempt < 100) {
      this.retryTimer = window.setTimeout(
        () => this.waitForTurnstile(attempt + 1),
        100,
      )
    }
  }
}
