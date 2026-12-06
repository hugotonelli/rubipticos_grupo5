require "test_helper"

class PaginasControllerTest < ActionDispatch::IntegrationTest
  test "cómo se juega es pública y explica partes, tipos y puntaje" do
    get como_se_juega_path

    assert_response :success
    assert_select "h2", "Las partes"
    assert_select "th", "Doble definición"
    assert_select "td", "Medio"
  end

  test "los ejemplos no son crípticos del catálogo" do
    get como_se_juega_path

    Criptico.activos.pluck(:respuesta).each do |respuesta|
      assert_no_match(/\b#{respuesta}\b/, response.body)
    end
  end
end
