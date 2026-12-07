# Rubípticos

Sitio para jugar crípticos (acertijos de palabras en español), hecho en Ruby on Rails.
Trabajo Final Integrador de TTPS opción Ruby 2026 (UNLP), grupo 5.

## Estado del proyecto

**Hecho**

- Base: CI, español y hora de Buenos Aires, layouts con menú, login del backend con roles
  (administrador y editor de puntajes) y permisos por controlador.
- Catálogo: validaciones del críptico y sincronización con la API (botón «Sincronizar ahora»,
  informe e historial). Backend de crípticos: filtros, estadísticas y activar o desactivar.
  Backend de ajustes: configuración (URL de la fuente y bienvenida) y puntajes (puntos por tipo
  y multiplicadores, también para el editor de puntajes).
- Juego, arranque: elegir nombre (cookie firmada, sugerencia `Pedrito_2`), elegir dificultad,
  botón Jugar y la partida con el enunciado (retoma la partida abierta).
- Mi jugador: cambiar el nombre y «empezar como otro jugador» (con aviso).
- Juego: responder (5 intentos), pistas (las vacías se saltean), rendirse y resolver con
  puntaje y racha; al terminar se ven la respuesta y la explicación.
- Mi racha (racha, mejor racha, puntos e historial) y tabla de posiciones (esta semana,
  histórico y mejores rachas, filtro por dificultad, insignias y jugador actual resaltado).
- Juego: cronómetro (solo visual; el tiempo oficial lo mide el servidor).
- Backend: jugadores (listar con puntos y racha, bloquear o activar, reiniciar la tabla de
  posiciones) y usuarios (alta, edición, rol y desactivar; un admin puede crear otros admins).
- Cómo se juega: partes de un críptico, paso a paso, tipos, partida, puntaje y rachas.

**Falta**

- Nada de lo obligatorio del enunciado. Opcional: el chatbot de reglas.

## Requisitos

| Herramienta | Versión | Para qué |
| --- | --- | --- |
| Ruby | 4.0.10 (ver `.ruby-version`) | Lenguaje |
| Bundler | 4.x | Gemas |
| Node.js | 22.12 o superior | Compilar el CSS (Bootstrap + Sass) |
| Yarn | 1.22 | Dependencias de JavaScript |
| SQLite | 3 | Base de datos |

Rails 8.1 se instala con `bundle install`.

## Cómo levantar el proyecto

### Linux y macOS

```sh
# 1. Ruby 4.0.10 (con rbenv; con asdf o mise es equivalente)
rbenv install 4.0.10

# 2. Dependencias
bundle install
yarn install

# 3. Base de datos: crea la base, carga el esquema y los datos iniciales (incluye el admin)
bin/rails db:setup

# 4. Servidor (usar bin/dev y no bin/rails server: bin/dev también compila el CSS)
bin/dev
```

Abrir <http://localhost:3000>.

### Windows

La forma recomendada es usar **WSL 2** (Ubuntu) y seguir los pasos de Linux dentro de WSL:

```powershell
wsl --install -d Ubuntu
```

Dentro de Ubuntu, instalar las dependencias de compilación antes de Ruby:

```sh
sudo apt update
sudo apt install -y git build-essential autoconf bison curl libssl-dev libyaml-dev libsqlite3-dev libreadline-dev zlib1g-dev libffi-dev
```

Después, Node.js 22 y Yarn (con nvm) y rbenv:

```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
source ~/.bashrc
nvm install 22
npm install -g yarn

git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
source ~/.bashrc
```

y por último los pasos 1 a 4 de Linux y macOS.

### Sin conexión a internet

`bin/rails db:setup` carga los crípticos desde la API, así que necesita internet. Si no hay red
(por ejemplo, en el coloquio), se puede servir una copia de la API en la misma máquina, como
explica el README de la API (no vale leer el archivo del disco: la sincronización es por HTTP).
Hay que bajarla antes, con internet:

```sh
git clone https://github.com/ecorrons/cryptics-api.git ~/cryptics-api
```

Y sin red:

```sh
cd ~/cryptics-api && gem install webrick && ruby -run -e httpd . -p 4567
```

En otra terminal, en el proyecto: entrar a `/admin/configuracion`, poner como URL de la fuente
`http://localhost:4567/v1/cryptics.json` y sincronizar desde el backend (o con
`bin/rails cripticos:sincronizar`).

### Actualizar después de un `git pull`

```sh
bundle install
yarn install
bin/rails db:migrate
```

Si cambian los datos iniciales, `bin/rails db:reset` borra la base local y la vuelve a crear con los seeds.

## Usuario administrador de prueba

| Email | Contraseña | Rol |
| --- | --- | --- |
| `admin@rubipticos.com` | `rubipticos` | Administrador |

El backend está en <http://localhost:3000/admin> (pide login).

## Comandos útiles

```sh
bin/rails test          # tests
bin/rubocop             # estilo (lo exige el CI)
bin/brakeman            # análisis de seguridad
bin/rails console       # probar modelos a mano
bin/rails routes        # ver las rutas
bin/rails cripticos:sincronizar  # sincronizar el catálogo desde la terminal (como el botón del backend)
```

## Modelo de datos

```
┌───────────────┐       ┌──────────────────────┐       ┌───────────────┐
│ tipos         │ 1   * │ cripticos            │ *   1 │ dificultades  │
├───────────────┤───────├──────────────────────┤───────├───────────────┤
│ nombre  único │       │ id_fuente     único  │       │ nombre  único │
│ puntos 10-1000│       │ enunciado, respuesta │       │ multiplicador │
│ descripcion   │       │ enumeracion          │       │   (0, 5]      │
└───────────────┘       │ definiciones (JSON)  │       │ tiempo (seg)  │
                        │ indicadores  (JSON)  │       └───────────────┘
                        │ materiales   (JSON)  │
                        │ ayuda, explicacion   │
                        │ autor, activo, origen│
                        │ desactivado_por_     │
                        │   sincronizacion     │
                        └──────────┬───────────┘
                                   │ 1
                                   │ *
┌──────────────────────┐ 1    * ┌──┴───────────────────────────┐
│ jugadores            │────────│ partidas                     │
├──────────────────────┤        ├──────────────────────────────┤
│ nombre (3-20)        │        │ estado: en_curso / resuelta /│
│ nombre_clave único   │        │   rendida                    │
│ token  único         │        │ iniciada_at, finalizada_at   │
│ bloqueado            │        │ intentos (0-5)               │
│ racha_actual         │        │ pistas_usadas (0-4)          │
│ mejor_racha          │        │ puntos                       │
│ ultimo_dia_jugado    │        │ UNIQUE(jugador, criptico)    │
└──────────────────────┘        └──────────────────────────────┘

users (backend): email único, rol (administrador / editor_puntajes), activo
configuraciones (una fila): url_fuente, texto_bienvenida, tabla_reiniciada_at
sincronizaciones: user, url, version, estado (exitosa / sin_cambios / fallida), mensaje,
                  creados, actualizados, desactivados, rechazados, detalle_rechazados (JSON)
```

### Validaciones

Se validan en **dos lugares**: en la base (migraciones) y en el modelo.

| Regla | Base de datos | Modelo |
| --- | --- | --- |
| Críptico: enunciado, respuesta, tipo y dificultad obligatorios | `null: false` + claves foráneas | `presence` + `belongs_to` |
| Críptico: id de la fuente único | índice único | `uniqueness` |
| Críptico: enumeración obligatoria, con la forma `(6)` o `(3,4)` | `null: false` + check | `presence` + `format` |
| Críptico: enumeración = largo de la respuesta sin tildes ni espacios | — | `validate` con `NormalizadorDeTexto` |
| Tipo y dificultad: solo los valores del enunciado, nombre único | check constraint + índice único | `inclusion` + `uniqueness` |
| Tipo: puntos enteros entre 10 y 1000 | check constraint | `numericality` |
| Dificultad: multiplicador mayor que 0 y hasta 5 | check constraint | `numericality` |
| Jugador: nombre de 3 a 20, único sin distinguir mayúsculas | check + índice único sobre `nombre_clave` | `length` + validación sobre `nombre_clave` |
| Partida: un críptico por jugador | índice único | `uniqueness(scope:)` |
| Partida: hasta 5 intentos y 4 pistas | check constraints | `numericality` |
| Usuario: rol válido | check constraint | `enum ... validate: true` |

## Decisiones de diseño

- **Modelos en castellano** (`Criptico`, `Tipo`, `Dificultad`). Como Rails pluraliza en inglés,
  las reglas de plural están en `config/initializers/inflections.rb` y hay que agregarlas
  **antes** de generar cada modelo nuevo.
- **Crípticos**: `id` numérico propio; el identificador de la API de la cátedra se guarda en
  `id_fuente` (único). Así las demás tablas los referencian con la convención de Rails.
  Los que ya no vienen en la fuente se desactivan (`activo`), no se borran.
- **Sincronización del catálogo** (`SincronizadorDeCripticos`, en `app/services`): GET por HTTP con
  timeout de 10 s; si falla la red o el JSON, no toca nada y queda registrada como fallida. Si la
  versión **y la URL** son las de la última sincronización exitosa, informa «Sin cambios» (si se
  cambia la URL a un fork o a un servidor local con la misma versión, se vuelve a sincronizar, como
  sugirió la cátedra en el foro). Procesa todo en una transacción. Decisiones propias, porque el
  enunciado no las cubre:
  - Un **id repetido** dentro del mismo catálogo: se usa la primera aparición y se rechazan las
    siguientes (el enunciado pide que los demás se procesen igual). Pasa en
    `cryptics_with_errors.json` con `cr-101`.
  - Un **catálogo vacío** se trata como error: procesarlo desactivaría todos los crípticos.
  - Sigue hasta 3 **redirecciones** (por ejemplo, si se configura la URL con `http://`).
  - La **enumeración** se guarda como texto, igual que en la API (`"(6)"`, o `"(3,4)"` si la
    respuesta tiene varias palabras), y se valida que la suma coincida con el largo de la respuesta.
  - **Origen** de un críptico: el host de la URL desde la que se sincronizó (la API de la cátedra,
    un fork o un servidor local), como respondió la cátedra en el foro. Si el mismo id llega
    después desde otra URL, se actualiza y su origen pasa a ser el nuevo.
  - Un críptico **desactivado por el sincronizador** (porque ya no venía) se reactiva si vuelve a
    aparecer; uno desactivado por un administrador queda desactivado.
  - En iniciales y finales se ignoran la puntuación y las palabras de unión (y, e, o, u, ni): en el
    catálogo real, cr-021 tiene material «álbum, casa y amor» y respuesta MAR.
  - `db:seed` sincroniza con la API, así que `db:setup` necesita conexión a internet.
- **Estadísticas de cada críptico** (backend): *veces jugado* cuenta todas las partidas;
  *porcentaje resuelto* es resueltas sobre terminadas (resueltas + rendidas), sin contar las que
  siguen en curso; *tiempo promedio* es el de las resueltas. Se calculan con consultas agrupadas
  (`Partida.estadisticas_por_criptico`), no una por críptico.
- **Activar o desactivar a mano** un críptico es decisión del administrador: el sincronizador no
  lo reactiva aunque vuelva a venir en la fuente.
- **Tipo y dificultad** son tablas propias porque sus puntos y multiplicadores se editan desde
  el backend. Su `nombre` es el identificador que usa la API (`facil`, `doble_definicion`, ...)
  y `to_s` devuelve el nombre para mostrar («Fácil», «Doble definición»).
- **Configuración**: una sola fila (`Configuracion.actual`). Guarda la URL **completa** del
  catálogo y no solo la base, para poder apuntar también a `cryptics_with_errors.json`.
  Se edita en `/admin/configuracion` (solo administradores); la URL tiene que ser http o https y
  la bienvenida de hasta 1000 caracteres, en el modelo y en la base.
- **Puntajes** (`/admin/puntajes`): puntos por tipo y multiplicadores, editables también por el
  editor de puntajes. No se editan el nombre (es el de la API) ni el tiempo de referencia (lo fija
  el enunciado). El multiplicador se guarda con 2 decimales. Las partidas ya resueltas conservan
  sus puntos.
- **Jugadores**: sin cuenta; los identifica un token (`has_secure_token`) que va en una cookie
  firmada. La racha se guarda en el jugador (`racha_actual`, `mejor_racha`, `ultimo_dia_jugado`)
  y `racha_vigente` la da por cortada (0) si no jugó ayer ni hoy.
- **Rachas**: un día cuenta solo si el jugador resolvió al menos un críptico (rendirse no
  cuenta), como respondió la cátedra en el foro. `Jugador#registrar_dia_jugado` suma 1 si jugó ayer, vuelve a
  1 si salteó un día y no hace nada si ya jugó hoy. Al resolver se llama antes de calcular los
  puntos, así el factor de racha cuenta el día de hoy (1 día = 1,05).
- **Pistas**: `Partida#pistas_disponibles` arma las pistas en orden y saltea las que no tienen
  nada que mostrar (por ejemplo, indicador y material en una doble definición). `pistas_usadas`
  cuenta solo las que se mostraron, así las vacías no restan puntos, como respondió la cátedra.
- **Hotwire**: la partida va dentro de un Turbo Frame, así responder, pedir pista o rendirse
  actualiza solo esa zona (los mensajes van dentro del frame). Stimulus se usa para el cronómetro,
  los tooltips y los filtros que se aplican solos.
- **Rutas de la partida**: responder, pedir pista y rendirse son acciones REST sobre la partida
  (`POST /partidas/:id/intentar`, `/pedir_pista`, `/rendirse`). Solo sobre partidas propias y
  en curso.
- **Usuarios del backend** (`/admin/usuarios`, `Admin::UsersController` sobre el modelo `User`):
  no se borran, se desactivan (quedan en el registro de las sincronizaciones). Uno mismo no puede
  cambiarse el rol ni desactivarse, para no quedarse sin acceso. Contraseña de al menos 8 caracteres.
- **Reiniciar la tabla de posiciones** guarda la fecha en `Configuracion#tabla_reiniciada_at` y la
  tabla cuenta solo las partidas terminadas después. No se borran partidas: cada críptico se juega
  una sola vez y las estadísticas de los crípticos las usan. Las rachas no se reinician.
- **Cómo se juega**: los ejemplos están inventados y no coinciden con ningún críptico del catálogo,
  para no regalar respuestas. Los puntos, multiplicadores y tiempos se leen de la base.
- **Agotar los 5 intentos** termina la partida como si se hubiera rendido: 0 puntos y se ve la
  respuesta (el enunciado no lo define).
- **Tabla de posiciones** (`TablaDePosiciones` arma una `FilaDePosicion` por jugador, una clase
  común sin tabla). Ordena por puntos y desempata por menor tiempo promedio. «Esta semana» cuenta
  desde el lunes. «Mejores rachas» ordena por racha activa y desempata por mejor racha; el filtro
  de dificultad solo se aplica a las pestañas de puntos. *Sin pistas* es el porcentaje de
  partidas terminadas que resolvió sin pedir pistas. Insignia según la mejor racha: bronce
  (3 días), plata (7) y oro (10, donde llega el bonus máximo). Los números se calculan en Ruby
  sobre las partidas de cada jugador: más simple de leer, y con los datos del TP alcanza.
- **Jugador actual**: el concern `JugadorActual` (incluido en `ApplicationController`) lee el token
  de la cookie firmada `jugador_token` y da `jugador_actual` en controladores y vistas;
  `before_action :requerir_jugador` manda a elegir nombre si todavía no tiene. Un jugador
  **bloqueado** (nombre ofensivo) no puede seguir jugando: tiene que crear un jugador nuevo, como
  sugirió la cátedra. Si el nombre está
  tomado, `SugeridorDeNombre` propone una variante (`Pedrito_2`). Los espacios al principio y al
  final del nombre se sacan solos antes de validar. Para que «Ñandú» y «ñandú»
  cuenten como el mismo nombre, se guarda `nombre_clave` (el nombre en minúsculas calculado en
  Ruby) con índice único: el `lower()` de SQLite solo entiende letras sin tilde. Si ya tiene
  jugador, no puede crear otro sin pasar por el aviso de «empezar como otro jugador».
- **Mi jugador** (`resource :jugador`): cambiar el nombre actualiza el mismo registro, así se
  conservan el historial, la racha y los puntos. «Empezar como otro jugador» (`destroy`) borra solo
  la cookie, después de un aviso; el jugador queda en la base y sigue en la tabla de posiciones.
- **Empezar a jugar** (`IniciadorDePartida`): el críptico se asigna al azar recién al apretar
  «Jugar» (entre los activos de esa dificultad que el jugador no jugó), así no se guarda nada en el
  navegador mientras elige; antes de mostrar el botón ya se verifica que le queden crípticos. Un jugador tiene como máximo una partida en curso (validación + índice
  único parcial): si cerró la pestaña, al volver a «Jugar» retoma esa.
- **Partidas**: el tiempo oficial es `finalizada_at - iniciada_at`, medido en el servidor.
  Los puntos se guardan al resolver, así un cambio de configuración no recalcula partidas viejas.
- **Validaciones en dos niveles**: en el modelo (`validates`) y en la base (`null: false`,
  índices únicos, claves foráneas y check constraints).
- **Lógica de negocio fuera de los controladores**: en los modelos y en servicios de
  `app/services` con la convención `Clase.call(...)`. Por ejemplo, `NormalizadorDeTexto`
  (sin tildes, mayúsculas, espacios ni signos; distingue la Ñ de la N).
- **Backend**: login con el generador de autenticación de Rails 8. Dos roles en `User`
  (`administrador` y `editor_puntajes`). Todos los controladores de `/admin` heredan de
  `Admin::BaseController`, que exige login y por defecto solo deja pasar administradores;
  los que también puede usar el editor lo declaran con `permitir_editor_de_puntajes`.
- **Fechas**: zona horaria de Buenos Aires; para "hoy" se usa siempre `Date.current`.
- **Interfaz** en español (`rails-i18n` y `config/locales/es.yml`), con Bootstrap y responsive.

## Forma de trabajo

Una rama por tarea y pull request a `main` (nadie trabaja directo sobre `main`).
El CI de GitHub corre tests, rubocop y los escaneos de seguridad en cada PR.
