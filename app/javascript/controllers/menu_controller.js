import { Controller } from "@hotwired/stimulus"

// A menu that opens and closes (website on phones and the backoffice "More" sheet).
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
