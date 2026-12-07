require "test_helper"

class PartidasControllerTest < ActionDispatch::IntegrationTest
  setup { @jugador = Jugador.create!(nombre: "Nueva") }

  test "sin jugador, primero pide el nombre y después vuelve a jugar" do
    get new_partida_path(dificultad: "medio")
    assert_redirected_to new_jugador_path

    post jugador_path, params: { jugador: { nombre: "Recien" } }
    assert_redirected_to new_partida_path(dificultad: "medio")
  end

  test "muestra las dificultades y después el botón Jugar" do
    jugar_como @jugador

    get new_partida_path
    assert_select "h2", "Fácil"
    assert_select "h2", "Avanzado"

    get new_partida_path(dificultad: "medio")
    assert_select "button", "Jugar"
  end

  test "Jugar crea la partida y muestra el enunciado sin la respuesta" do
    jugar_como @jugador

    assert_difference -> { Partida.count }, 1 do
      post partidas_path, params: { dificultad: "medio" }
    end
    partida = Partida.last
    assert_redirected_to partida_path(partida)

    follow_redirect!
    assert_select "p", cripticos(:camisa).enunciado
    assert_select "p", "(6)"
    assert_no_match "CAMISA", response.body, "la respuesta nunca viaja al navegador antes de terminar"
  end

  test "si dejó una partida abierta, al volver a Jugar la retoma" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    get new_partida_path
    assert_redirected_to partida_path(partida)
  end

  test "si no quedan crípticos de esa dificultad, lo avisa" do
    jugar_como jugadores(:pedrito)

    post partidas_path, params: { dificultad: "facil" }

    assert_redirected_to new_partida_path
    assert_match "Ya jugaste todos", flash[:alert]
  end

  test "no se puede ver la partida de otro jugador" do
    jugar_como @jugador

    get partida_path(partidas(:pedrito_mora))

    assert_response :not_found
  end

  test "un jugador bloqueado no puede jugar y puede crear uno nuevo" do
    jugar_como jugadores(:bloqueado)

    get new_partida_path
    assert_redirected_to new_jugador_path
    assert_match "bloqueado", flash[:alert]

    follow_redirect!
    assert_response :success
    assert_select "h1", "Elegí tu nombre"

    post jugador_path, params: { jugador: { nombre: "Arrepentido" } }
    assert_redirected_to new_partida_path
    follow_redirect!
    assert_response :success
  end

  test "si no le quedan crípticos de esa dificultad, no muestra el botón Jugar" do
    jugar_como jugadores(:pedrito)

    get new_partida_path(dificultad: "facil")

    assert_select "button", { text: "Jugar", count: 0 }
    assert_select ".alert", /Ya jugaste todos/
  end

  test "responder mal vuelve a la partida, sin mostrar la respuesta" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    post intentar_partida_path(Partida.last), params: { respuesta: "PANTALON" }

    assert_redirected_to partida_path(partida)
    follow_redirect!
    assert_select ".alert", /incorrecta/
    assert_no_match "CAMISA", response.body
  end

  test "al resolver muestra los puntos, la respuesta y la explicación" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }

    post intentar_partida_path(Partida.last), params: { respuesta: "camisa" }
    follow_redirect!

    assert Partida.last.resuelta?
    assert_select "strong", "CAMISA"
    assert_match "CA + MI + SA", response.body
  end

  test "al rendirse muestra la respuesta y la explicación" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }

    post rendirse_partida_path(Partida.last)
    follow_redirect!

    assert Partida.last.rendida?
    assert_select "strong", "CAMISA"
  end

  test "agotar los 5 intentos termina la partida como rendida" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }

    5.times { post intentar_partida_path(Partida.last), params: { respuesta: "nada" } }

    partida = Partida.last
    assert partida.rendida?
    assert_equal 0, partida.puntos
  end

  test "pedir pista vuelve a la partida y muestra el tipo" do
    tipos(:contenedor).update!(descripcion: "Una pieza va dentro de otra.")
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    post pedir_pista_partida_path(partida)
    assert_redirected_to partida_path(partida)
    follow_redirect!

    assert_match "Contenedor", response.body
    assert_select "[data-controller=tooltip][title]"
    assert_select "button", "Siguiente pista: Definición"
  end

  test "una dificultad con formato raro en la URL muestra la elección de dificultad" do
    jugar_como @jugador

    get new_partida_path, params: { dificultad: { a: "b" } }

    assert_response :success
    assert_select "h1", "¿Qué dificultad querés?"
  end

  test "no se puede responder la partida de otro jugador" do
    jugar_como @jugador

    post intentar_partida_path(partidas(:pedrito_mora)), params: { respuesta: "MORA" }

    assert_response :not_found
  end

  test "no se puede seguir jugando una partida terminada" do
    jugar_como jugadores(:pedrito)
    partida = partidas(:pedrito_mora)

    post pedir_pista_partida_path(partida)

    assert_redirected_to partida_path(partida)
    assert_equal "Esta partida ya terminó.", flash[:alert]
  end

  test "el cronómetro recibe la hora de inicio como número" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    get partida_path(partida)

    assert_select "[data-controller=cronometro][data-cronometro-inicio-value=?]", partida.iniciada_at.to_i.to_s
  end

  test "una respuesta vacía no gasta un intento" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    post intentar_partida_path(partida), params: { respuesta: "   " }

    assert_redirected_to partida_path(partida)
    assert_equal "Escribí una respuesta.", flash[:alert]
    assert_equal 0, partida.reload.intentos
  end

  test "la partida va dentro de un Turbo Frame y los mensajes se ven una sola vez" do
    jugar_como @jugador
    post partidas_path, params: { dificultad: "medio" }
    partida = Partida.last

    post intentar_partida_path(partida), params: { respuesta: "PANTALON" }
    follow_redirect!

    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(partida)} .alert", /incorrecta/
    assert_select ".alert", count: 1
  end
end
