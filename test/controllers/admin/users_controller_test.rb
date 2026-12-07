require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "lista los usuarios" do
    get admin_users_path

    assert_response :success
    assert_select "td", /one@example.com/
  end

  test "un admin crea otro admin" do
    assert_difference -> { User.count }, 1 do
      post admin_users_path, params: { user: { email_address: "nueva@rubipticos.com", password: "secreta123",
                                               password_confirmation: "secreta123", rol: "administrador" } }
    end

    assert_redirected_to admin_users_path
    assert User.find_by!(email_address: "nueva@rubipticos.com").administrador?
  end

  test "con datos inválidos vuelve al formulario con 422" do
    post admin_users_path, params: { user: { email_address: "no-es-un-email", password: "corta", rol: "editor_puntajes" } }

    assert_response :unprocessable_content
    assert_select ".alert-danger"
  end

  test "edita el rol y desactiva a otro usuario sin cambiarle la contraseña" do
    otro = users(:two)
    digest = otro.password_digest

    patch admin_user_path(otro), params: { user: { rol: "administrador", activo: "0", password: "" } }

    otro.reload
    assert otro.administrador?
    assert_not otro.activo?
    assert_equal digest, otro.password_digest
  end

  test "no puede cambiarse el rol ni desactivarse a sí mismo" do
    patch admin_user_path(users(:one)), params: { user: { rol: "editor_puntajes", activo: "0" } }

    assert users(:one).reload.administrador?
    assert users(:one).activo?
  end

  test "el editor de puntajes no puede administrar usuarios" do
    sign_in_as users(:two)

    get admin_users_path
    assert_redirected_to admin_root_path

    assert_no_difference -> { User.count } do
      post admin_users_path, params: { user: { email_address: "x@x.com", password: "secreta123", rol: "administrador" } }
    end
  end
end
