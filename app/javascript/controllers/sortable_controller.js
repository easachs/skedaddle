import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"
import Sortable from "sortablejs"

// Drags stops within a day and between days.
export default class extends Controller {
  static values = { url: String, day: Number }

  connect() {
    this.sortable = Sortable.create(this.element, {
      group: "stops", handle: "[data-handle]", draggable: "[data-stop-id]", animation: 150,
      onEnd: ({ to, from, oldIndex, newIndex }) => {
        if (to !== from || oldIndex !== newIndex) this.save(to)
      }
    })
  }

  disconnect() {
    this.sortable.destroy()
  }

  async save(list) {
    const stop_ids = [...list.querySelectorAll("[data-stop-id]")].map((stop) => stop.dataset.stopId)

    await Turbo.fetch(this.urlValue, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content
      },
      body: JSON.stringify({ day: list.dataset.sortableDayValue, stop_ids })
    }).catch(() => {})

    // Pins change color with their day, and if saving failed this puts the stop back.
    Turbo.visit(window.location.href, { action: "replace" })
  }
}
