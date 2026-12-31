import { Controller } from "@hotwired/stimulus"

// Keeps the end of a trip on or after its start, moving it along so the trip stays the same length.
export default class extends Controller {
  static targets = ["start", "end"]

  connect() {
    this.previous = this.startTarget.valueAsDate
  }

  move() {
    const start = this.startTarget.valueAsDate
    if (!start) return

    const end = this.endTarget.valueAsDate
    if (this.previous && end) this.endTarget.valueAsDate = new Date(end.getTime() + (start - this.previous))
    this.endTarget.min = this.startTarget.value
    this.previous = start
  }
}
