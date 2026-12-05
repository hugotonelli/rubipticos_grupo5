require "test_helper"

class PartidasHelperTest < ActionView::TestCase
  test "resalta la definición cuando ya se pidió esa pista" do
    partida = Partida.new(criptico: cripticos(:camisa), pistas_usadas: 2, estado: :en_curso)

    assert_includes enunciado_con_pistas(partida), "<mark>una prenda</mark>"
  end

  test "el texto que viene de la API se escapa" do
    criptico = cripticos(:camisa)
    criptico.enunciado = "<script>alert(1)</script> Mi metido en el hogar da una prenda"
    partida = Partida.new(criptico: criptico, pistas_usadas: 4, estado: :en_curso)

    html = enunciado_con_pistas(partida)

    assert_not_includes html, "<script>"
    assert_includes html, "<strong>Mi</strong>"
  end
end
