require "test_helper"

class Admin::ConfiguracionesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "muestra la configuración actual" do
    get edit_admin_configuracion_path

    assert_response :success
    assert_select "input[name='configuracion[url_fuente]'][value=?]", configuraciones(:actual).url_fuente
  end

  test "guarda la URL de la fuente y el texto de bienvenida" do
    url = "http://localhost:4567/v1/cryptics_with_errors.json"
    patch admin_configuracion_path, params: { configuracion: { url_fuente: url, texto_bienvenida: "¡Hola!" } }

    assert_redirected_to edit_admin_configuracion_path
    assert_equal url, Configuracion.actual.url_fuente
    assert_equal "¡Hola!", Configuracion.actual.texto_bienvenida
  end

  test "la bienvenida nueva aparece en la portada" do
    patch admin_configuracion_path, params: { configuracion: { texto_bienvenida: "Texto nuevo de prueba" } }

    get root_path
    assert_select "p.lead", "Texto nuevo de prueba"
  end

  test "una URL que no es http ni https se rechaza y no se guarda" do
    patch admin_configuracion_path, params: { configuracion: { url_fuente: "archivo.json" } }

    assert_response :unprocessable_content
    assert_select ".alert-danger", /URL/
    assert_equal configuraciones(:actual).url_fuente, Configuracion.actual.url_fuente
  end

  test "el editor de puntajes no puede ver ni cambiar la configuración" do
    sign_in_as users(:two)

    get edit_admin_configuracion_path
    assert_redirected_to admin_root_path

    patch admin_configuracion_path, params: { configuracion: { texto_bienvenida: "Hackeado" } }
    assert_redirected_to admin_root_path
    assert_not_equal "Hackeado", Configuracion.actual.texto_bienvenida
  end
end
