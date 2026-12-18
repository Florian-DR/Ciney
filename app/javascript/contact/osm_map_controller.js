import { Controller } from "@hotwired/stimulus"
import * as L from "leaflet"

// Carte OpenStreetMap de la page Contact (décision du 26/11).
// Tuiles OpenStreetMap, sans cookie : pas besoin de consentement.
// L'itinéraire s'ouvre dans Google Maps via le bouton placé sous la carte.
export default class extends Controller {
  static values = {
    lat: Number,
    lng: Number,
    zoom: { type: Number, default: 13 },
    label: String
  }

  connect() {
    this.map = L.map(this.element, {
      center: [this.latValue, this.lngValue],
      zoom: this.zoomValue,
      scrollWheelZoom: false // la page continue de défiler quand on passe sur la carte
    })

    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">OpenStreetMap</a> contributors'
    }).addTo(this.map)

    const icon = L.divIcon({
      className: "osm-map__marker",
      html: '<i class="fa-solid fa-location-dot" aria-hidden="true"></i>',
      iconSize: [36, 44],
      iconAnchor: [18, 42],
      popupAnchor: [0, -38]
    })

    L.marker([this.latValue, this.lngValue], { icon, alt: this.labelValue, title: this.labelValue })
      .addTo(this.map)
      .bindPopup(this.labelValue)
  }

  disconnect() {
    // Turbo garde les pages en cache : on libère la carte en quittant la page.
    this.map?.remove()
    this.map = null
  }
}
