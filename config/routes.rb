Rails.application.routes.draw do
  # ---------- Website público ----------
  root "website#show"

  # ---------- Widget de marcação (sem login) ----------
  scope "marcar", module: :widget, as: :widget do
    get "/", to: "bookings#new", as: :start
    get "horarios", to: "bookings#slots", as: :slots
    get "dados", to: "bookings#details", as: :details
    post "/", to: "bookings#create", as: :reservations
    get ":token/codigo", to: "verifications#new", as: :verification
    post ":token/codigo", to: "verifications#create"
    post ":token/reenviar", to: "verifications#resend", as: :resend_code
  end

  # Gestão da marcação pelo cliente (link enviado por SMS/email)
  get "m/:token", to: "widget/manage#show", as: :manage_booking
  delete "m/:token", to: "widget/manage#destroy"
  get "m/:token/calendario.ics", to: "widget/manage#ics", as: :booking_ics

  # ---------- Autenticação ----------
  resource :session, only: %i[new create destroy], path: "entrar"
  resources :passwords, param: :token, only: %i[new create edit update], path: "palavra-passe"

  # ---------- Backoffice ----------
  namespace :admin do
    root "dashboard#show"
    get "agenda", to: "agenda#show", as: :agenda

    resources :bookings, path: "marcacoes" do
      patch :transition, on: :member
    end
    resources :services, path: "servicos", except: :show
    resources :service_categories, path: "categorias", except: :show
    resources :team_members, path: "equipa", except: :show do
      resource :schedule, only: %i[edit update], path: "horario"
      resources :time_offs, only: %i[index new create destroy], path: "ausencias"
    end
    resources :clients, path: "clientes", only: %i[index show update]
    resource :settings, only: %i[edit update], path: "definicoes"
    resource :google_calendar, only: %i[show destroy], path: "google-calendar", controller: "google_calendar" do
      get :connect
      get :callback
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
