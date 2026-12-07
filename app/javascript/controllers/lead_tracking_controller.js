import { Controller } from "@hotwired/stimulus"

// Pages de remerciement : compte une demande envoyée (événement GA4
// « generate_lead »), seulement si les statistiques ont été acceptées.
export default class extends Controller {
  static values = { form: String }

  connect() {
    // Aperçu tiré du cache Turbo (retour arrière) : déjà compté.
    if (document.documentElement.hasAttribute("data-turbo-preview")) return

    // Laisse le contrôleur de consentement charger Google Analytics d'abord.
    setTimeout(() => this.track(), 0)
  }

  track() {
    if (!document.cookie.split("; ").includes("analytics_consent=accepted")) return
    if (typeof window.gtag !== "function") return

    window.gtag("event", "generate_lead", { formulaire: this.formValue })
  }
}
