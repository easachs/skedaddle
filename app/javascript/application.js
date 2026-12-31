import { Turbo } from "@hotwired/turbo-rails"
import "controllers"

// A form in the dialog that succeeds redirects to a whole page. Go there rather than looking for a frame in it.
document.addEventListener("turbo:frame-missing", (event) => {
  event.preventDefault()
  Turbo.visit(event.detail.response.url)
})

// Trips refresh whenever anyone changes them. Leave alone whatever this person is typing in.
document.addEventListener("turbo:before-morph-element", (event) => {
  const { target } = event
  if (target.matches?.("[data-editing]") && target.contains(document.activeElement)) event.preventDefault()
})

// The server does not know which panels are open, so a refresh would close them.
document.addEventListener("turbo:before-morph-attribute", (event) => {
  if (event.target.matches?.("details") && event.detail.attributeName === "open") event.preventDefault()
})

document.addEventListener("turbo:submit-end", (event) => {
  const editing = event.target.closest("[data-editing]")
  if (!editing || !event.detail.success) return

  event.target.reset()
  if (editing.matches("details")) {
    editing.open = false
    document.activeElement?.blur()
  }
})

Turbo.config.forms.confirm = (message) => {
  const dialog = document.getElementById("confirm")
  dialog.querySelector("[data-message]").textContent = message
  dialog.returnValue = ""
  dialog.showModal()

  return new Promise((resolve) => {
    dialog.addEventListener("close", () => resolve(dialog.returnValue === "yes"), { once: true })
  })
}
