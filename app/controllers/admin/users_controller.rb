# Usuarios del backend: alta, edición, rol y desactivar. Solo administradores (un admin puede crear
# otros admins). No se borran porque quedan en el registro de las sincronizaciones.
module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[edit update]

    def index
      @users = User.order(:email_address)
    end

    def new
      @user = User.new
    end

    def create
      @user = User.new(params.expect(user: %i[email_address password password_confirmation rol]))

      if @user.save
        redirect_to admin_users_path, notice: "Se creó el usuario #{@user.email_address}.", status: :see_other
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
    end

    # Si la contraseña queda vacía, no se cambia.
    def update
      if @user.update(params.expect(user: campos_editables))
        redirect_to admin_users_path, notice: "Se guardó el usuario #{@user.email_address}.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def set_user
      @user = User.find(params.expect(:id))
    end

    # Uno mismo no puede cambiarse el rol ni desactivarse: se quedaría sin acceso al backend.
    def campos_editables
      campos = %i[email_address password password_confirmation]
      campos += %i[rol activo] unless @user == Current.user
      campos
    end
  end
end
