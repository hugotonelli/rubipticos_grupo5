# Reiniciar la tabla de posiciones guarda esta fecha: la tabla cuenta solo las partidas posteriores.
# No se borran partidas (cada críptico se juega una sola vez y las estadísticas las usan).
class AgregaTablaReiniciadaAtAConfiguraciones < ActiveRecord::Migration[8.1]
  def change
    add_column :configuraciones, :tabla_reiniciada_at, :datetime
  end
end
