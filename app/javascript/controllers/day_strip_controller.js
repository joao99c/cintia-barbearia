import { Controller } from "@hotwired/stimulus"

// The widget's day strip: keeps the chosen day in view.
export default class extends Controller {
  static targets = ["selected"]

  connect() {
    if (this.hasSelectedTarget) this.selectedTarget.scrollIntoView({ block: "nearest", inline: "center" })
  }
}
