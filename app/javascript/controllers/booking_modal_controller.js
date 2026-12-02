import { Controller } from "@hotwired/stimulus"

// Widget de marcação no website.
// Os botões "Marcar" chamam open(); o <turbo-frame id="booking"> carrega o
// fluxo de marcação (servido pelo Rails) dentro de um <dialog>.
//
//   <a href="/marcar?service_id=3" data-action="booking-modal#open"
//      data-booking-modal-service-id-param="3">Marcar</a>
//
// Sem JavaScript, o link abre a página /marcar normalmente.
export default class extends Controller {
  static targets = ["dialog", "frame"]

  connect() {
    // Conteúdo inicial do frame ("A carregar…", traduzido no servidor) para repor ao fechar.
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

  // Clique fora da janela (no fundo escurecido) fecha-a.
  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  // Ao fechar: liberta o scroll e volta ao início para a próxima marcação.
  reset() {
    document.documentElement.classList.remove("overflow-hidden")
    this.frameTarget.removeAttribute("src")
    this.frameTarget.innerHTML = this.placeholder
  }
}
