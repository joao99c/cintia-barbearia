import { Controller } from "@hotwired/stimulus"

// Campo do código: aceita só dígitos e envia sozinho quando tem 6
// (o iPhone e o Android preenchem-no a partir do SMS: autocomplete="one-time-code").
export default class extends Controller {
  static targets = ["input"]

  check() {
    const digits = this.inputTarget.value.replace(/\D/g, "").slice(0, 6)
    this.inputTarget.value = digits
    if (digits.length === 6) this.element.requestSubmit()
  }
}
