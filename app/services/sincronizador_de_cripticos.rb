require "net/http"

# Trae el catálogo de la API y lo guarda en la base, siguiendo las reglas de sincronización
# del enunciado. Devuelve la Sincronizacion registrada.
class SincronizadorDeCripticos
  TIMEOUT_SEGUNDOS = 10
  # Por si la URL redirige (http a https en GitHub Pages).
  MAXIMO_REDIRECCIONES = 3

  class ErrorDeFuente < StandardError; end

  def self.call(usuario:, url: Configuracion.actual.url_fuente)
    new(usuario: usuario, url: url).call
  end

  def initialize(usuario:, url:)
    @usuario = usuario
    @url = url
    @conteo = { creados: 0, actualizados: 0, desactivados: 0 }
    @rechazados = []
  end

  def call
    catalogo = leer_catalogo
    version = catalogo["version"].to_s

    return registrar(:sin_cambios, version: version) if Sincronizacion.ya_sincronizada?(version: version, url: @url)

    Criptico.transaction do
      procesar(catalogo["cripticos"])
      registrar(:exitosa, version: version)
    end
  rescue ErrorDeFuente, ActiveRecord::ActiveRecordError => error
    fallar(error.message)
  rescue StandardError => error
    # Error no previsto: queda en el log y el admin ve la sincronización como fallida.
    Rails.error.report(error, handled: true, context: { url: @url })
    fallar("Error inesperado al sincronizar (#{error.class}). Se registró en el log.")
  end

  private

  def leer_catalogo
    datos = JSON.parse(descargar)
    unless datos.is_a?(Hash) && datos["version"].present? && datos["cripticos"].is_a?(Array)
      raise ErrorDeFuente, "El JSON no tiene el formato esperado (faltan «version» o «cripticos»)."
    end
    # Si viene vacío, procesarlo desactivaría todo el catálogo.
    raise ErrorDeFuente, "El catálogo vino vacío: no se desactivó nada." if datos["cripticos"].empty?

    datos
  rescue JSON::ParserError
    raise ErrorDeFuente, "El JSON de la fuente está mal formado y no se pudo leer."
  end

  def descargar(url = @url, redirecciones_restantes = MAXIMO_REDIRECCIONES)
    uri = URI.parse(url)
    raise ErrorDeFuente, "La URL de la fuente tiene que ser http o https." unless uri.is_a?(URI::HTTP)

    respuesta = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                open_timeout: TIMEOUT_SEGUNDOS, read_timeout: TIMEOUT_SEGUNDOS,
                                ssl_timeout: TIMEOUT_SEGUNDOS) do |http|
      http.get(uri.request_uri)
    end

    if respuesta.is_a?(Net::HTTPRedirection) && redirecciones_restantes.positive?
      return descargar(URI.join(uri, respuesta["location"]).to_s, redirecciones_restantes - 1)
    end
    raise ErrorDeFuente, "La fuente respondió con el código HTTP #{respuesta.code}." unless respuesta.is_a?(Net::HTTPSuccess)

    cuerpo = respuesta.body.to_s.dup.force_encoding(Encoding::UTF_8)
    raise ErrorDeFuente, "La respuesta de la fuente no es texto UTF-8 válido." unless cuerpo.valid_encoding?

    cuerpo
  rescue Timeout::Error
    raise ErrorDeFuente, "La fuente no respondió en #{TIMEOUT_SEGUNDOS} segundos."
  rescue URI::InvalidURIError, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError, Net::ProtocolError => error
    raise ErrorDeFuente, "No se pudo conectar con la fuente: #{error.message}"
  end

  def procesar(items)
    @tipos = Tipo.all.index_by(&:nombre)
    @dificultades = Dificultad.all.index_by(&:nombre)
    vistos = Set.new

    items.each do |datos|
      id = datos.is_a?(Hash) ? datos["id"].to_s : ""

      if id.blank?
        rechazar("(sin id)", "falta el id")
      elsif vistos.include?(id)
        rechazar(id, "el id está repetido en el catálogo (se usó la primera aparición)")
      else
        vistos << id
        guardar(datos)
      end
    end

    desactivar_ausentes(vistos.to_a)
  end

  def guardar(datos)
    criptico = Criptico.find_or_initialize_by(id_fuente: datos["id"].to_s)
    nuevo = criptico.new_record?
    criptico.assign_attributes(atributos(datos))

    # Si lo había desactivado la sincronización y volvió, se reactiva (si fue un admin, no).
    if criptico.desactivado_por_sincronizacion?
      criptico.activo = true
      criptico.desactivado_por_sincronizacion = false
    end

    return rechazar(criptico.id_fuente, motivo_de_rechazo(criptico, datos)) unless criptico.valid?
    return unless criptico.changed?

    criptico.save!
    @conteo[nuevo ? :creados : :actualizados] += 1
  end

  def atributos(datos)
    {
      enunciado: datos["enunciado"],
      enumeracion: datos["enumeracion"].to_s.delete(" "), # "(6)", o "(3,4)" si son varias palabras
      respuesta: datos["respuesta"],
      definiciones: Array(datos["definiciones"]),
      indicadores: Array(datos["indicadores"]),
      materiales: Array(datos["material"]), # en el JSON la clave es «material», en singular
      tipo: @tipos[datos["tipo"]],
      dificultad: @dificultades[datos["dificultad"]],
      ayuda: datos["ayuda"],
      explicacion: datos["explicacion"],
      autor: datos["autor"],
      origen: origen
    }
  end

  # El origen es el host de la fuente (API de la cátedra, un fork o un servidor local).
  def origen
    @origen ||= begin
      uri = URI.parse(@url)
      uri.port == uri.default_port ? uri.host : "#{uri.host}:#{uri.port}"
    end
  end

  def motivo_de_rechazo(criptico, datos)
    { tipo: "tipo", dificultad: "dificultad" }.each do |campo, nombre|
      next unless criptico.public_send(campo).nil? && datos[nombre].present?

      criptico.errors.delete(campo)
      criptico.errors.add(campo, "«#{datos[nombre]}» no existe")
    end
    criptico.errors.full_messages.to_sentence
  end

  def rechazar(id, motivo)
    @rechazados << { "id" => id, "motivo" => motivo }
  end

  def desactivar_ausentes(ids_en_la_fuente)
    @conteo[:desactivados] = Criptico.activos.where.not(id_fuente: ids_en_la_fuente)
                                     .update_all(activo: false, desactivado_por_sincronizacion: true,
                                                 updated_at: Time.current)
  end

  def fallar(mensaje)
    @conteo.transform_values! { 0 }
    @rechazados = []
    registrar(:fallida, mensaje: mensaje)
  end

  def registrar(estado, version: nil, mensaje: nil)
    Sincronizacion.create!(
      user: @usuario,
      url: @url,
      estado: estado,
      version: version,
      mensaje: mensaje,
      **@conteo,
      rechazados: @rechazados.size,
      detalle_rechazados: @rechazados
    )
  end
end
