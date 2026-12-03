import { Controller } from "@hotwired/stimulus"

// Code field: accepts digits only and submits by itself at 6
// (iPhone and Android fill it from the SMS: autocomplete="one-time-code").
export default class extends Controller {
  static targets = ["input"]

  check() {
    const digits = this.inputTarget.value.replace(/\D/g, "").slice(0, 6)
    this.inputTarget.value = digits
    if (digits.length === 6) this.element.requestSubmit()
  }
}
