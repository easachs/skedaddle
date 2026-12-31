import { Controller } from "@hotwired/stimulus"

// Opens as soon as its frame has something in it.
export default class extends Controller {
  static targets = ["frame"]

  open() {
    if (!this.element.open) this.element.showModal()
  }

  close() {
    this.element.close()
  }

  backdrop({ target }) {
    if (target === this.element) this.close()
  }

  // Forget the page, so that following the same link opens it again.
  clear() {
    this.frameTarget.removeAttribute("src")
    this.frameTarget.replaceChildren()
  }
}
