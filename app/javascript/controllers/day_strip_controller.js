import { Controller } from "@hotwired/stimulus"

// Faixa de dias do widget: mantém o dia escolhido visível.
export default class extends Controller {
  static targets = ["selected"]

  connect() {
    if (this.hasSelectedTarget) this.selectedTarget.scrollIntoView({ block: "nearest", inline: "center" })
  }
}
