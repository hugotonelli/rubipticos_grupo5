# El jugador del sitio público se identifica con su token en una cookie firmada.
# En la cookie va solo el token: puntos, racha y partidas están en la base.
module JugadorActual
  extend ActiveSupport::Concern

  COOKIE = :jugador_token

  included do
    helper_method :jugador_actual
  end

  private

  def jugador_actual
    return @jugador_actual if defined?(@jugador_actual)

    token = cookies.signed[COOKIE]
    @jugador_actual = token.present? ? Jugador.find_by(token: token) : nil
  end

  def requerir_jugador
    if jugador_actual&.bloqueado?
      return redirect_to new_jugador_path,
                         alert: "Tu nombre fue bloqueado por un administrador. Para seguir jugando, creá un jugador nuevo."
    end
    return if jugador_actual

    # Para volver a donde estaba después de elegir el nombre.
    session[:volver_despues_de_elegir_nombre] = request.fullpath if request.get? || request.head?
    redirect_to new_jugador_path, notice: "Para jugar, primero elegí un nombre."
  end

  def recordar_jugador(jugador)
    cookies.signed.permanent[COOKIE] = { value: jugador.token, httponly: true, same_site: :lax }
    @jugador_actual = jugador
  end

  def olvidar_jugador
    cookies.delete(COOKIE)
    @jugador_actual = nil
  end
end
