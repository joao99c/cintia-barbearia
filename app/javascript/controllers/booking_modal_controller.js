import { Controller } from "@hotwired/stimulus"

// Booking widget on the website.
// The "Book" buttons call open(); the <turbo-frame id="booking"> loads the
// booking flow (served by Rails) inside a <dialog>.
//
//   <a href="/book?service_id=3" data-action="booking-modal#open"
//      data-booking-modal-service-id-param="3">Book</a>
//
// Without JavaScript, the link opens the /book page normally.
export default class extends Controller {
  static targets = ["dialog", "frame"]

  connect() {
    // Initial frame content (the "loading" text, translated on the server) to restore on close.
    if (this.hasFrameTarget) this.placeholder = this.frameTarget.innerHTML
  }

  open(event) {
    if (!this.hasDialogTarget || typeof this.dialogTarget.showModal !== "function") return
    event.preventDefault()

    const url = new URL(this.frameTarget.dataset.startUrl, window.location.origin)
    const serviceId = event.params.serviceId
    if (serviceId) url.searchParams.set("service_id", serviceId)

    this.frameTarget.src = url.pathname + url.search
    this.dialogTarget.showModal()
    document.documentElement.classList.add("overflow-hidden")
  }

  close() {
    this.dialogTarget.close()
  }

  // A click outside the dialog (on the dimmed backdrop) closes it.
  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  // On close: release scrolling and go back to the start for the next booking.
  reset() {
    document.documentElement.classList.remove("overflow-hidden")
    this.frameTarget.removeAttribute("src")
    this.frameTarget.innerHTML = this.placeholder
  }
}
