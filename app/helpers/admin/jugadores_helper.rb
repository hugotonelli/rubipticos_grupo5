module Admin
  module JugadoresHelper
    def badge_de_bloqueado(jugador)
      if jugador.bloqueado?
        tag.span("Bloqueado", class: "badge text-bg-secondary")
      else
        tag.span("Activo", class: "badge text-bg-success")
      end
    end

    def boton_activar_bloquear(jugador, clase: "btn btn-sm")
      bloquear = !jugador.bloqueado?
      button_to bloquear ? "Bloquear" : "Activar",
                admin_jugador_path(jugador),
                method: :patch,
                params: { jugador: { bloqueado: bloquear } },
                class: "#{clase} #{bloquear ? "btn-outline-secondary" : "btn-outline-success"}",
                form: { class: "d-inline" }
    end
  end
end
