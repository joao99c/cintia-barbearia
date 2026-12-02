import { Controller } from "@hotwired/stimulus"

// Menu que abre e fecha (website no telemóvel e folha "Mais" do backoffice).
export default class extends Controller {
  static targets = ["panel", "button"]

  toggle() {
    this.panelTarget.hidden ? this.open() : this.close()
  }

  open() {
    this.panelTarget.hidden = false
    this.buttonTargets.forEach((button) => button.setAttribute("aria-expanded", "true"))
  }

  close() {
    this.panelTarget.hidden = true
    this.buttonTargets.forEach((button) => button.setAttribute("aria-expanded", "false"))
  }
}
