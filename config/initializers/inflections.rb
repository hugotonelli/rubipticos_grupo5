# Be sure to restart your server when you modify this file.

# Plurales en castellano (Rails pluraliza en inglés: "jugador" daría "jugadors").
# Hay que agregar la regla antes de generar el modelo. Van de a una palabra porque una regla
# general rompería users y sessions.
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "configuracion", "configuraciones"
  inflect.irregular "definicion", "definiciones"
  inflect.irregular "dificultad", "dificultades"
  inflect.irregular "indicador", "indicadores"
  inflect.irregular "jugador", "jugadores"
  inflect.irregular "material", "materiales"
  inflect.irregular "pista", "pistas"
  inflect.irregular "posicion", "posiciones"
  inflect.irregular "sincronizacion", "sincronizaciones"
end
