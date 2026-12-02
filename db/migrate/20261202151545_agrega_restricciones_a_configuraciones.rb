# Las mismas reglas que valida el modelo Configuracion.
class AgregaRestriccionesAConfiguraciones < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :configuraciones, "url_fuente LIKE 'http://%' OR url_fuente LIKE 'https://%'",
                         name: "configuraciones_url_http"
    add_check_constraint :configuraciones, "length(texto_bienvenida) <= 1000",
                         name: "configuraciones_bienvenida_largo"
  end
end
