import { Controller } from "@hotwired/stimulus"

// Filters that apply as soon as the value changes.
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
