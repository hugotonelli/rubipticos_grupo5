# Se puede correr varias veces sin duplicar (find_or_create_by!).
# Los nombres de tipo y dificultad son los de la API, porque la sincronización los busca así.

[
  { nombre: "facil", multiplicador: 1, tiempo: 60 },
  { nombre: "medio", multiplicador: 2, tiempo: 180 },
  { nombre: "avanzado", multiplicador: 3, tiempo: 300 }
].each do |atributos|
  Dificultad.find_or_create_by!(nombre: atributos[:nombre]) do |dificultad|
    dificultad.assign_attributes(atributos)
  end
end

[
  { nombre: "anagrama", descripcion: "Reordenar las letras del material." },
  { nombre: "oculta", descripcion: "La respuesta está escrita de corrido dentro del material." },
  { nombre: "charada", descripcion: "Se pegan piezas una detrás de otra." },
  { nombre: "contenedor", descripcion: "Una pieza va dentro de otra." },
  { nombre: "inversion", descripcion: "El material se lee al revés." },
  { nombre: "supresion", descripcion: "Se quita una letra del principio, del final o del medio." },
  { nombre: "homofono", descripcion: "Una palabra que suena igual a otra. En castellano: h muda, b/v, s/c/z, ll/y." },
  { nombre: "doble_definicion", descripcion: "Dos definiciones de la misma palabra. No hay indicador ni material." },
  { nombre: "iniciales", descripcion: "Las primeras letras de palabras seguidas." },
  { nombre: "finales", descripcion: "Las últimas letras de palabras seguidas." },
  { nombre: "sustitucion", descripcion: "Se cambia una letra por otra." },
  { nombre: "simbolos", descripcion: "Abreviaturas convencionales: números romanos, puntos cardinales, elementos químicos, notas musicales." },
  { nombre: "combinada", descripcion: "Dos o más operaciones en el mismo enunciado." }
].each do |atributos|
  Tipo.find_or_create_by!(nombre: atributos[:nombre]) do |tipo|
    tipo.descripcion = atributos[:descripcion]
    tipo.puntos = 100
  end
end

Configuracion.actual

# Admin de prueba (las credenciales están en el README).
admin = User.find_or_create_by!(email_address: "admin@rubipticos.com") do |user|
  user.password = "rubipticos"
  user.rol = :administrador
end

# El catálogo se carga con el mismo sincronizador del backend (necesita internet).
sincronizacion = SincronizadorDeCripticos.call(usuario: admin)
puts "Sincronización del catálogo: #{sincronizacion.resumen}"
