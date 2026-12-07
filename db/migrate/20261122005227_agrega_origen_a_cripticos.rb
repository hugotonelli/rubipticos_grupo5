# origen: "catedra" o "propio" (después pasó a ser el host de la fuente, ver 20261128141907).
# desactivado_por_sincronizacion: para reactivar solo los que desactivó la sincronización.
class AgregaOrigenACripticos < ActiveRecord::Migration[8.1]
  def change
    add_column :cripticos, :origen, :string, null: false, default: "catedra"
    add_column :cripticos, :desactivado_por_sincronizacion, :boolean, null: false, default: false
    add_index :cripticos, :origen
    add_check_constraint :cripticos, "origen IN ('catedra', 'propio')", name: "cripticos_origen_valido"
  end
end
