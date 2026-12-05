require "test_helper"

class JugadorTest < ActiveSupport::TestCase
  test "el nombre tiene entre 3 y 20 caracteres" do
    assert_not Jugador.new(nombre: "Pe").valid?
    assert_not Jugador.new(nombre: "P" * 21).valid?
    assert Jugador.new(nombre: "Pep").valid?
  end

  test "el nombre es único sin distinguir mayúsculas" do
    assert_not Jugador.new(nombre: "PEDRITO").valid?
  end

  test "saca los espacios al principio y al final" do
    assert_equal "Juana", Jugador.new(nombre: "  Juana ").nombre
  end

  test "genera un token al crearse" do
    assert Jugador.create!(nombre: "Juana").token.present?
  end

  test "la racha se corta si no jugó ayer ni hoy" do
    jugador = jugadores(:pedrito)
    assert_equal 4, jugador.racha_vigente
    assert_equal 4, jugador.racha_vigente(Date.current + 1)
    assert_equal 0, jugador.racha_vigente(Date.current + 2)
  end

  test "un jugador que nunca jugó no tiene racha" do
    assert_equal 0, Jugador.create!(nombre: "Nuevo").racha_vigente
  end

  test "el primer día jugado empieza la racha en 1" do
    jugador = Jugador.create!(nombre: "Nuevo")
    jugador.registrar_dia_jugado

    assert_equal 1, jugador.reload.racha_actual
    assert_equal 1, jugador.mejor_racha
    assert_equal Date.current, jugador.ultimo_dia_jugado
  end

  test "jugar de nuevo el mismo día no suma" do
    jugador = jugadores(:pedrito) # ya jugó hoy, con racha 4
    jugador.registrar_dia_jugado

    assert_equal 4, jugador.reload.racha_actual
  end

  test "jugar al día siguiente suma 1" do
    jugador = jugadores(:pedrito)
    jugador.registrar_dia_jugado(Date.current + 1)

    assert_equal 5, jugador.reload.racha_actual
    assert_equal 6, jugador.mejor_racha
  end

  test "si saltea un día, la racha vuelve a 1 y la mejor se conserva" do
    jugador = jugadores(:pedrito)
    jugador.registrar_dia_jugado(Date.current + 2)

    assert_equal 1, jugador.reload.racha_actual
    assert_equal 6, jugador.mejor_racha
  end

  test "si supera su mejor racha, la mejor se actualiza" do
    jugador = jugadores(:pedrito)
    jugador.update!(racha_actual: 6)
    jugador.registrar_dia_jugado(Date.current + 1)

    assert_equal 7, jugador.reload.mejor_racha
  end

  test "puntos totales y crípticos resueltos salen de sus partidas resueltas" do
    jugador = jugadores(:pedrito)

    assert_equal 100, jugador.puntos_totales
    assert_equal 1, jugador.cripticos_resueltos
  end

  test "visibles no incluye a los bloqueados" do
    assert_not_includes Jugador.visibles, jugadores(:bloqueado)
  end

  test "el nombre es único sin distinguir mayúsculas, también con Ñ y tildes" do
    Jugador.create!(nombre: "Ñandú")

    assert_not Jugador.new(nombre: "ñandú").valid?
    assert_not Jugador.new(nombre: "ÑANDÚ").valid?
  end

  test "si la base rechaza un nombre repetido (dos altas al mismo tiempo), guardar lo informa sin romper" do
    Jugador.create!(nombre: "Simultaneo")
    jugador = Jugador.new(nombre: "simultaneo")
    def jugador.nombre_disponible = nil # simula que la validación pasó antes de que el otro se guardara

    assert_not jugador.guardar
    assert jugador.errors.of_kind?(:nombre, :taken)
  end

  test "saca los espacios invisibles al principio y al final y no los acepta en el medio" do
    assert_equal "Pedro", Jugador.new(nombre: "\u00A0Pedro\u200B").nombre
    assert_not Jugador.new(nombre: "Pe\u200Bdrito").valid?
  end
end
