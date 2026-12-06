Rails.application.routes.draw do
  # Sitio público
  root "inicio#index"
  get "como-se-juega", to: "paginas#como_se_juega", as: :como_se_juega
  # Jugador actual
  resource :jugador, only: %i[new create edit update destroy]
  # Partidas
  resources :partidas, only: %i[new create show] do
    member do
      post :intentar
      post :pedir_pista
      post :rendirse
    end
  end
  resource :racha, only: :show
  resources :posiciones, only: :index

  # Login del backend
  resource :session
  resources :passwords, param: :token

  # Backend
  namespace :admin do
    root "inicio#index"
    resources :sincronizaciones, only: %i[index create show]
    resources :cripticos, only: %i[index show update]
    resource :configuracion, only: %i[edit update]
    resources :puntajes, only: :index
    resources :tipos, only: %i[edit update]
    resources :dificultades, only: %i[edit update]
    resources :jugadores, only: %i[index update] do
      collection { post :reiniciar_tabla }
    end
    resources :users, path: "usuarios", only: %i[index new create edit update]
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
