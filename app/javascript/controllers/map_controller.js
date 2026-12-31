import { Controller } from "@hotwired/stimulus"
import { loadGoogleMaps } from "lib/google_maps"

// Pins a trip's places. The canvas is permanent, so the map keeps its position while the page around it changes.
export default class extends Controller {
  static targets = ["canvas"]
  static values = { center: Object, pins: Array }

  async connect() {
    this.markers = new Map()

    try {
      const maps = await loadGoogleMaps()
      const [{ Map: GoogleMap, InfoWindow }, { AdvancedMarkerElement, PinElement }] = await Promise.all([
        maps.importLibrary("maps"), maps.importLibrary("marker")
      ])
      if (!this.hasCanvasTarget) return

      Object.assign(this, { AdvancedMarkerElement, PinElement, info: new InfoWindow() })
      this.map = new GoogleMap(this.canvasTarget, {
        center: this.centerValue, zoom: 12, mapId: "DEMO_MAP_ID", streetViewControl: false, mapTypeControl: false,
        keyboardShortcuts: false, gestureHandling: "cooperative"
      })
      this.draw()
      this.fit()
    } catch (error) {
      console.warn(error)
      this.canvasTarget.textContent = "The map could not be loaded."
    }
  }

  pinsValueChanged() {
    if (this.map) this.draw()
  }

  draw() {
    this.markers.forEach((marker) => { marker.map = null })
    this.markers.clear()

    this.pinsValue.forEach((pin) => {
      const { element } = new this.PinElement({
        background: pin.color, borderColor: "white", glyphColor: "white", glyph: pin.day ? String(pin.day) : undefined,
        scale: pin.day ? 1.1 : 0.7
      })
      const marker = new this.AdvancedMarkerElement({
        map: this.map, position: { lat: pin.lat, lng: pin.lon }, title: pin.name, content: element,
        zIndex: pin.day ? 1 : 0, gmpClickable: true
      })
      marker.addListener("click", () => this.describe(pin, marker))
      this.markers.set(pin.id, marker)
    })
  }

  // Show the planned days, or the city when nothing is planned yet.
  fit() {
    const planned = this.pinsValue.filter((pin) => pin.day)
    if (planned.length < 2) return

    const bounds = new google.maps.LatLngBounds()
    planned.forEach((pin) => bounds.extend({ lat: pin.lat, lng: pin.lon }))
    this.map.fitBounds(bounds, 48)
  }

  show({ params: { place } }) {
    const pin = this.pinsValue.find(({ id }) => id === place)
    const marker = this.markers.get(place)
    if (!pin || !marker) return

    this.map.panTo(marker.position)
    this.describe(pin, marker)
    this.canvasTarget.scrollIntoView({ block: "nearest", behavior: "smooth" })
  }

  // Names come from third parties, so build nodes rather than interpolating HTML.
  describe(pin, marker) {
    const content = document.createElement("div")
    const name = document.createElement("strong")
    const address = document.createElement("span")
    content.className = "info-window"
    name.textContent = pin.name
    address.textContent = pin.address
    content.append(name, address)

    this.info.setContent(content)
    this.info.open(this.map, marker)
  }
}
