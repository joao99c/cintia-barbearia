import { Controller } from "@hotwired/stimulus"

// Horário semanal: desativa as horas dos dias de folga.
export default class extends Controller {
  static targets = ["toggle", "fields"]

  connect() {
    this.toggle()
  }

  toggle() {
    const open = this.toggleTarget.checked
    this.fieldsTarget.classList.toggle("opacity-40", !open)
    this.fieldsTarget.querySelectorAll("input").forEach((input) => (input.disabled = !open))
  }
}
