import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { inicio: Number }
  connect() {
    // La hora de inicio llega en segundos desde 1970 (Safari no entiende el texto con zona horaria)
    this.horaInicio = new Date(this.inicioValue * 1000)
    // Actualiza ahora y después cada segundo
    this.actualizar()
    this.intervalo = setInterval(() => {
      this.actualizar()
    }, 1000);
  }

  disconnect() {
    clearInterval(this.intervalo)
  }

  actualizar() {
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
    return String(numero).padStart(2, "0")
  }
}
