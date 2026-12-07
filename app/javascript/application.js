// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "@popperjs/core"
import "bootstrap"

// Formulaires Contact et Séjours professionnels : ils sont dans un turbo-frame
// pour afficher les erreurs sans recharger la page. Après un envoi réussi, le
// serveur redirige vers une page de remerciement qui n'a pas ce frame : on
// affiche alors cette page en entier au lieu du message « Content missing ».
const FULL_PAGE_FRAMES = ["contact_inquiry", "team_building_inquiry"]

document.addEventListener("turbo:frame-missing", (event) => {
  if (!FULL_PAGE_FRAMES.includes(event.target.id)) return

  event.preventDefault()
  event.detail.visit(event.detail.response.url)
})
