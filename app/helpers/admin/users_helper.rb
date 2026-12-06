module Admin
  module UsersHelper
    ROLES = { "administrador" => "Administrador", "editor_puntajes" => "Editor de puntajes" }.freeze

    def nombre_de_rol(rol)
      ROLES.fetch(rol.to_s, rol)
    end

    def opciones_de_rol
      ROLES.invert.to_a
    end
  end
end
