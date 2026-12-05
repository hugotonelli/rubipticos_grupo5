module PartidasHelper
  # Etiqueta con la que se resalta cada parte del enunciado cuando se muestra su pista.
  MARCAS = { definiciones: "mark", indicadores: "em", materiales: "strong" }.freeze

  # El enunciado con las partes resaltadas según las pistas que ya pidió (o todas, si terminó).
  # El texto viene de la API: se escapa antes de agregar las etiquetas, y sanitize solo deja esas.
  def enunciado_con_pistas(partida)
    criptico = partida.criptico
    texto = ERB::Util.html_escape(criptico.enunciado).to_str

    partes_a_resaltar(partida).each do |parte|
      Array(criptico.public_send(parte)).each do |fragmento|
        escapado = ERB::Util.html_escape(fragmento).to_str
        texto = texto.sub(escapado, "<#{MARCAS[parte]}>#{escapado}</#{MARCAS[parte]}>")
      end
    end

    sanitize(texto, tags: MARCAS.values)
  end

  private

  def partes_a_resaltar(partida)
    partes = []
    partes << :definiciones if partida.terminada? || partida.pista_mostrada?(:definiciones)
    partes.push(:indicadores, :materiales) if partida.terminada? || partida.pista_mostrada?(:indicadores_y_material)
    partes
  end
end
