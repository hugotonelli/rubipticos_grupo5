# Jugador actual: elegir nombre (new/create), cambiar el nombre (edit/update)
# y empezar como otro jugador (destroy).
class JugadoresController < ApplicationController
  allow_unauthenticated_access
  # Si ya tiene un jugador, no se crea otro en silencio: «empezar como otro jugador» necesita un
  # aviso antes, porque el anterior no se puede recuperar. Si está bloqueado, sí puede crear uno nuevo.
  before_action :redirigir_si_ya_tiene_jugador, only: %i[new create]
  before_action :requerir_jugador, only: %i[edit update destroy]

  def new
    @jugador = Jugador.new
  end

  def create
    @jugador = Jugador.new(params.expect(jugador: [ :nombre ]))

    if @jugador.guardar
      recordar_jugador(@jugador)
      redirect_to session.delete(:volver_despues_de_elegir_nombre) || new_partida_path,
                  notice: "¡Hola, #{@jugador.nombre}!", status: :see_other
    else
      @sugerencia = sugerencia_si_esta_tomado(@jugador)
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @jugador = jugador_actual
  end

  def update
    # Se busca aparte para que, si el nombre no es válido, el menú siga mostrando el anterior.
    @jugador = Jugador.find(jugador_actual.id)
    @jugador.assign_attributes(params.expect(jugador: [ :nombre ]))

    if @jugador.guardar
      redirect_to edit_jugador_path, notice: "Listo, ahora te llamás #{@jugador.nombre}.", status: :see_other
    else
      @sugerencia = sugerencia_si_esta_tomado(@jugador)
      render :edit, status: :unprocessable_content
    end
  end

  # Solo borra la cookie: el jugador queda en la base y sigue en la tabla de posiciones.
  def destroy
    olvidar_jugador
    redirect_to new_jugador_path, notice: "Listo. Elegí un nombre para tu nuevo jugador.", status: :see_other
  end

  private

  def redirigir_si_ya_tiene_jugador
    redirect_to new_partida_path if jugador_actual && !jugador_actual.bloqueado?
  end

  def sugerencia_si_esta_tomado(jugador)
    SugeridorDeNombre.call(jugador.nombre) if jugador.errors.of_kind?(:nombre, :taken)
  end
end
