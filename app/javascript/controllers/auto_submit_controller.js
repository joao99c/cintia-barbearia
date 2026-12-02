import { Controller } from "@hotwired/stimulus"

// Filtros que se aplicam assim que o valor muda.
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
