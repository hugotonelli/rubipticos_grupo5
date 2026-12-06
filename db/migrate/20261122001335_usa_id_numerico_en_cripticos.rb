# id numérico propio; el id de la API va en id_fuente. Se saca version (es del catálogo, no de cada
# críptico). Se recrea la tabla porque SQLite no deja cambiar la clave primaria.
class UsaIdNumericoEnCripticos < ActiveRecord::Migration[8.1]
  def up
    drop_table :cripticos

    create_table :cripticos do |t|
      t.string :id_fuente, null: false
      t.text :enunciado, null: false
      t.integer :enumeracion
      t.string :respuesta, null: false
      t.json :definiciones, null: false, default: []
      t.json :indicadores, null: false, default: []
      t.json :materiales, null: false, default: []
      t.text :ayuda
      t.text :explicacion
      t.string :autor
      t.boolean :activo, null: false, default: true
      t.references :tipo, null: false, foreign_key: true
      t.references :dificultad, null: false, foreign_key: true

      t.timestamps
    end
    add_index :cripticos, :id_fuente, unique: true
    add_index :cripticos, :activo
  end

  def down
    drop_table :cripticos

    create_table :cripticos, id: :string do |t|
      t.string :version
      t.text :enunciado, null: false
      t.integer :enumeracion
      t.string :respuesta, null: false
      t.text :ayuda
      t.text :explicacion
      t.string :autor
      t.json :definiciones
      t.json :indicadores
      t.json :materiales
      t.references :tipo, null: false, foreign_key: true
      t.references :dificultad, null: false, foreign_key: true
      t.boolean :activo, null: false, default: true

      t.timestamps
    end
    add_index :cripticos, :activo
  end
end
