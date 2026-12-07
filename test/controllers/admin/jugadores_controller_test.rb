require "test_helper"

class Admin::JugadoresControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "lista los jugadores con sus puntos" do
    get admin_jugadores_path

    assert_response :success
    assert_select "td", "Pedrito"
    assert_select "td", "100"
  end

  test "filtra los bloqueados" do
    get admin_jugadores_path, params: { visibilidad: "bloqueados" }

    assert_select "td", "Ofensivo"
    assert_select "td", { text: "Pedrito", count: 0 }
  end

  test "bloquea y vuelve a activar un jugador" do
    jugador = jugadores(:pedrito)

    patch admin_jugador_path(jugador), params: { jugador: { bloqueado: true } }
    assert_redirected_to admin_jugadores_path
    assert jugador.reload.bloqueado?

    patch admin_jugador_path(jugador), params: { jugador: { bloqueado: false } }
    assert_not jugador.reload.bloqueado?
  end

  test "un jugador bloqueado deja de aparecer en la tabla de posiciones" do
    patch admin_jugador_path(jugadores(:pedrito)), params: { jugador: { bloqueado: true } }

    get posiciones_path
    assert_select "td", { text: /Pedrito/, count: 0 }
  end

  test "el editor de puntajes no puede ver ni bloquear jugadores" do
    sign_in_as users(:two)

    get admin_jugadores_path
    assert_redirected_to admin_root_path

    patch admin_jugador_path(jugadores(:pedrito)), params: { jugador: { bloqueado: true } }
    assert_not jugadores(:pedrito).reload.bloqueado?
  end

  test "reinicia la tabla de posiciones" do
    post reiniciar_tabla_admin_jugadores_path

    assert_redirected_to admin_jugadores_path
    assert_not_nil Configuracion.actual.tabla_reiniciada_at
  end

  test "el editor de puntajes no puede reiniciar la tabla" do
    sign_in_as users(:two)

    post reiniciar_tabla_admin_jugadores_path

    assert_nil Configuracion.actual.tabla_reiniciada_at
  end
end
