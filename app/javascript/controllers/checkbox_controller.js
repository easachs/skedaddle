import { Controller } from "@hotwired/stimulus"

// Selects everything in a group, or clears it when everything is already selected.
export default class extends Controller {
  static targets = ["checkbox"]

  toggle() {
    const checked = !this.checkboxTargets.every((checkbox) => checkbox.checked)
    this.checkboxTargets.forEach((checkbox) => { checkbox.checked = checked })
  }
}
