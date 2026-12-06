import { Controller } from "@hotwired/stimulus"

// Envía el formulario apenas cambia un filtro, sin botón.
export default class extends Controller {
  enviar() {
    this.element.requestSubmit()
  }
}
