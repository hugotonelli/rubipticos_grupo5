require "test_helper"

class Admin::PuntajesControllerTest < ActionDispatch::IntegrationTest
  test "el administrador ve los puntos de cada tipo y los multiplicadores" do
    sign_in_as users(:one)
    get admin_puntajes_path

    assert_response :success
    assert_select "td", "Doble definición"
    assert_select "td", "×2"
  end

  test "el editor de puntajes también entra y ve el link en el menú" do
    sign_in_as users(:two)
    get admin_puntajes_path

    assert_response :success
    assert_select "nav a", "Puntajes"
    assert_select "nav a", { text: "Configuración", count: 0 }
  end

  test "sin login pide ingresar" do
    get admin_puntajes_path
    assert_redirected_to new_session_path
  end

  test "el editor cambia los puntos de un tipo" do
    sign_in_as users(:two)
    tipo = tipos(:anagrama)

    get edit_admin_tipo_path(tipo)
    assert_response :success

    patch admin_tipo_path(tipo), params: { tipo: { puntos: 150 } }
    assert_redirected_to admin_puntajes_path
    assert_equal 150, tipo.reload.puntos
  end

  test "puntos fuera de 10 a 1000 se rechazan y no se guardan" do
    sign_in_as users(:two)
    tipo = tipos(:anagrama)

    [ 5, 1001 ].each do |puntos|
      patch admin_tipo_path(tipo), params: { tipo: { puntos: puntos } }
      assert_response :unprocessable_content
    end
    assert_equal 100, tipo.reload.puntos
  end

  test "no se puede cambiar el nombre del tipo, solo los puntos" do
    sign_in_as users(:one)
    tipo = tipos(:anagrama)

    patch admin_tipo_path(tipo), params: { tipo: { nombre: "oculta", puntos: 120 } }
    assert_equal "anagrama", tipo.reload.nombre
    assert_equal 120, tipo.puntos
  end

  test "cambiar los puntos no recalcula las partidas ya resueltas" do
    sign_in_as users(:one)
    partida = partidas(:pedrito_mora)

    assert_no_changes -> { partida.reload.puntos } do
      patch admin_tipo_path(partida.criptico.tipo), params: { tipo: { puntos: 900 } }
    end
  end

  test "el editor cambia el multiplicador de una dificultad, también con decimales" do
    sign_in_as users(:two)
    dificultad = dificultades(:medio)

    patch admin_dificultad_path(dificultad), params: { dificultad: { multiplicador: "2.5" } }
    assert_redirected_to admin_puntajes_path
    assert_equal 2.5, dificultad.reload.multiplicador
  end

  test "un multiplicador de 0 o mayor que 5 se rechaza" do
    sign_in_as users(:two)
    dificultad = dificultades(:medio)

    [ "0", "0.001", "6" ].each do |multiplicador|
      patch admin_dificultad_path(dificultad), params: { dificultad: { multiplicador: multiplicador } }
      assert_response :unprocessable_content
    end
    assert_equal 2, dificultad.reload.multiplicador
  end

  test "el tiempo de referencia no se puede cambiar desde el backend" do
    sign_in_as users(:one)
    dificultad = dificultades(:facil)

    patch admin_dificultad_path(dificultad), params: { dificultad: { multiplicador: "1", tiempo: 999 } }
    assert_equal 60, dificultad.reload.tiempo
  end
end
