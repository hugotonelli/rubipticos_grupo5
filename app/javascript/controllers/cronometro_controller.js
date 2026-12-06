import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="cronometro"
export default class extends Controller {
  static values = { inicio: String }
  connect() {
    // La hora viene en string con el -3 de Buenos Aires y se convierte a hora local
    this.horaInicio = new Date(this.inicioValue)
    // Actualiza la primera vez y define actualización cada un segundo
    this.actualizar()
    this.intervalo = setInterval(() => {
      this.actualizar()
    }, 1000);
  }

  disconnect() {
    clearInterval(this.intervalo)
  }

  actualizar() {
    // Diferencia en milisegundos
    let segundosTranscurridos = (Date.now() - this.horaInicio) / 1000

    const horas = Math.floor(segundosTranscurridos / 3600)
    segundosTranscurridos -= horas * 3600

    const minutos = Math.floor(segundosTranscurridos / 60)
    segundosTranscurridos -= minutos * 60

    const segundos = Math.floor(segundosTranscurridos)

    // Sólo muestra sección de hora si es necesario
    const horasTexto = horas? `${this.pad(horas)}:` : ""

    this.element.textContent = `${horasTexto}${this.pad(minutos)}:${this.pad(segundos)}`
  }

  pad(numero) {
    // Agrega padding de ceros en caso de que el número no tenga dos dígitos
    return String(numero).padStart(2, "0")
  }
}
