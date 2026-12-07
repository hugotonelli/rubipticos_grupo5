# Base del backend: login y solo administradores, salvo las secciones con permitir_editor_de_puntajes.
module Admin
  class BaseController < ApplicationController
    layout "admin"

    before_action :rechazar_usuario_inactivo
    before_action :requerir_administrador

    def self.permitir_editor_de_puntajes(**opciones)
      skip_before_action :requerir_administrador, **opciones
    end

    private

    def rechazar_usuario_inactivo
      return if Current.user.activo?

      terminate_session
      redirect_to new_session_path, alert: "Tu usuario está desactivado."
    end

    def requerir_administrador
      return if Current.user.administrador?

      redirect_to admin_root_path, alert: "No tenés permiso para entrar a esa sección."
    end
  end
end
