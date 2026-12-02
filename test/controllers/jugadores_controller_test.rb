require "test_helper"

class JugadoresControllerTest < ActionDispatch::IntegrationTest
  test "elegir un nombre crea el jugador, guarda la cookie y lleva a jugar" do
    assert_difference -> { Jugador.count }, 1 do
      post jugador_path, params: { jugador: { nombre: "  Juana " } }
    end

    assert_redirected_to new_partida_path
    assert cookies[JugadorActual::COOKIE.to_s].present?
    assert_equal "Juana", Jugador.last.nombre

    follow_redirect!
    assert_select "h1", "¿Qué dificultad querés?"
  end

  test "si el nombre está tomado (sin importar mayúsculas), avisa y sugiere otro" do
    assert_no_difference -> { Jugador.count } do
      post jugador_path, params: { jugador: { nombre: "pedrito" } }
    end

    assert_response :unprocessable_content
    assert_select ".alert", /Pedrito_2|pedrito_2/
  end

  test "un nombre muy corto se rechaza" do
    post jugador_path, params: { jugador: { nombre: "Al" } }

    assert_response :unprocessable_content
    assert_select ".invalid-feedback"
  end

  test "si ya tiene jugador, no le pide nombre de nuevo" do
    jugar_como jugadores(:pedrito)
    get new_jugador_path

    assert_redirected_to new_partida_path
  end

  test "si ya tiene jugador, no puede crear otro sin pasar por el aviso" do
    jugar_como jugadores(:pedrito)

    assert_no_difference -> { Jugador.count } do
      post jugador_path, params: { jugador: { nombre: "OtroMas" } }
    end
    assert_redirected_to new_partida_path
  end

  test "Mi jugador muestra el nombre actual para cambiarlo" do
    jugar_como jugadores(:pedrito)
    get edit_jugador_path

    assert_response :success
    assert_select "input[name='jugador[nombre]'][value=?]", "Pedrito"
  end

  test "cambiar el nombre conserva el mismo jugador, con sus partidas y su racha" do
    pedrito = jugadores(:pedrito)
    jugar_como pedrito

    assert_no_difference -> { Jugador.count } do
      patch jugador_path, params: { jugador: { nombre: "Pedro" } }
    end

    assert_redirected_to edit_jugador_path
    pedrito.reload
    assert_equal "Pedro", pedrito.nombre
    assert_equal 1, pedrito.partidas.count
    assert_equal 4, pedrito.racha_actual
  end

  test "puede cambiar solo las mayúsculas de su propio nombre" do
    pedrito = jugadores(:pedrito)
    jugar_como pedrito

    patch jugador_path, params: { jugador: { nombre: "PEDRITO" } }

    assert_redirected_to edit_jugador_path
    assert_equal "PEDRITO", pedrito.reload.nombre
  end

  test "si el nombre nuevo está tomado, no lo cambia y sugiere otro" do
    pedrito = jugadores(:pedrito)
    jugar_como pedrito

    patch jugador_path, params: { jugador: { nombre: "ofensivo" } }

    assert_response :unprocessable_content
    assert_select ".alert", /ofensivo_2/
    assert_equal "Pedrito", pedrito.reload.nombre
  end

  test "sin jugador, Mi jugador primero pide elegir un nombre" do
    get edit_jugador_path

    assert_redirected_to new_jugador_path
  end

  test "un jugador bloqueado no puede cambiarse el nombre" do
    bloqueado = jugadores(:bloqueado)
    jugar_como bloqueado

    patch jugador_path, params: { jugador: { nombre: "Arrepentido" } }

    assert_redirected_to new_jugador_path
    assert_equal "Ofensivo", bloqueado.reload.nombre
  end

  test "empezar como otro jugador borra la cookie pero el jugador queda en la base" do
    jugar_como jugadores(:pedrito)

    assert_no_difference -> { Jugador.count } do
      delete jugador_path
    end

    assert_redirected_to new_jugador_path
    assert cookies[JugadorActual::COOKIE.to_s].blank?

    follow_redirect!
    assert_response :success
    assert_select "h1", "Elegí tu nombre"
  end

  test "después de empezar de nuevo puede crear otro jugador" do
    jugar_como jugadores(:pedrito)
    delete jugador_path

    assert_difference -> { Jugador.count }, 1 do
      post jugador_path, params: { jugador: { nombre: "Juana" } }
    end
    assert_redirected_to new_partida_path
  end
end
