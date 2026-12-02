import { Controller } from "@hotwired/stimulus"

// Avisos que desaparecem sozinhos.
export default class extends Controller {
  static values = { after: Number }

  connect() {
    if (this.afterValue > 0) this.timeout = setTimeout(() => this.close(), this.afterValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  close() {
    this.element.remove()
  }
}
