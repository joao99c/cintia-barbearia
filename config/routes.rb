Rails.application.routes.draw do
  # ---------- Public website ----------
  root "website#show"

  # ---------- Booking widget (no login) ----------
  scope "book", module: :widget, as: :widget do
    get "/", to: "bookings#new", as: :start
    get "times", to: "bookings#slots", as: :slots
    get "details", to: "bookings#details", as: :details
    post "/", to: "bookings#create", as: :reservations
    get ":token/code", to: "verifications#new", as: :verification
    post ":token/code", to: "verifications#create"
    post ":token/resend", to: "verifications#resend", as: :resend_code
  end

  # The client manages their booking from the link sent by SMS/email (kept short for SMS).
  get "b/:token", to: "widget/manage#show", as: :manage_booking
  delete "b/:token", to: "widget/manage#destroy"
  get "b/:token/calendar.ics", to: "widget/manage#ics", as: :booking_ics

  # ---------- Authentication ----------
  resource :session, only: %i[new create destroy], path: "sign-in"
  resources :passwords, param: :token, only: %i[new create edit update], path: "password"

  # ---------- Backoffice ----------
  namespace :admin do
    root "dashboard#show"
    get "agenda", to: "agenda#show", as: :agenda

    resources :bookings do
      patch :transition, on: :member
    end
    resources :services, except: :show
    resources :service_categories, path: "categories", except: :show
    resources :team_members, path: "team", except: :show do
      resource :schedule, only: %i[edit update]
      resources :time_offs, only: %i[index new create destroy], path: "time-off"
    end
    resources :clients, only: %i[index show update]
    resource :settings, only: %i[edit update]
    resource :google_calendar, only: %i[show destroy], path: "google-calendar", controller: "google_calendar" do
      get :connect
      get :callback
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
