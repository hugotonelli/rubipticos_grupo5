import { Controller } from "@hotwired/stimulus"
import "bootstrap"

// Bootstrap no activa los tooltips solo: hay que crearlos (y con Turbo, en cada página).
export default class extends Controller {
  connect() {
    this.tooltip = new window.bootstrap.Tooltip(this.element)
  }

  disconnect() {
    this.tooltip.dispose()
  }
}
