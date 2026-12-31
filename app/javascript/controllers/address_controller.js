import { Controller } from "@hotwired/stimulus"
import { loadGoogleMaps } from "lib/google_maps"

// Suggests destinations as you type. Without Google Maps it is still a perfectly good text field.
export default class extends Controller {
  async load() {
    if (this.autocomplete) return

    this.autocomplete = true
    const maps = await loadGoogleMaps().catch(() => null)
    if (!maps) return

    const { Autocomplete } = await maps.importLibrary("places")
    new Autocomplete(this.element, { types: ["(regions)"], fields: ["formatted_address"] })
  }

  // Enter picks a suggestion when the list is open, and only submits when it is not.
  keydown(event) {
    const open = [...document.querySelectorAll(".pac-container")].some((list) => list.offsetParent !== null)
    if (event.key === "Enter" && open) event.preventDefault()
  }
}
