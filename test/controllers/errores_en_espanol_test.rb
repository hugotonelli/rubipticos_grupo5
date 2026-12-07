require "test_helper"

class ErroresEnEspanolTest < ActiveSupport::TestCase
  test "las páginas de error están en español" do
    %w[400 404 406-unsupported-browser 422 500].each do |pagina|
      html = Rails.root.join("public", "#{pagina}.html").read
      assert_includes html, '<html lang="es">', pagina
    end
  end
end
