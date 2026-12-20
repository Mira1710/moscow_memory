Rails.application.routes.draw do
  get "mini-app", to: redirect { |params, request|
    target = URI.parse(ENV.fetch("MINI_APP_FRONTEND_URL", "http://localhost:8080/"))
    target.query = request.query_string.presence
    target.to_s
  }, as: :mini_app

  scope "api/v1/mini-app", module: "api/v1", defaults: { format: :json } do
    get "/", to: "mini_app#show", as: :api_mini_app
    post "mode", to: "mini_app#mode"
    post "complete", to: "mini_app#complete"
    post "petitions", to: "mini_app#create_petition"
    post "sign", to: "mini_app#sign"
    post "observations", to: "mini_app#observe"
    get "observations/:id/photo", to: "mini_app#photo", as: :api_mini_app_photo
  end

  delete "tab_session", to: "tab_sessions#destroy"
  post "launch_subscriptions", to: "launch_subscriptions#create", as: :launch_subscriptions

  namespace :admin do
    get "/", to: "places#index", as: :root
    get "login", to: "sessions#new", as: :login
    post "login", to: "sessions#create", as: :session
    delete "logout", to: "sessions#destroy", as: :logout
    get "setup", to: "sessions#setup", as: :setup
    post "setup", to: "sessions#create_owner"
    get "map", to: "sections#map", as: :map
    get "routes", to: "sections#routes", as: :walking_routes
    get "forum", to: "sections#forum", as: :forum
    get "about", to: "sections#about", as: :about
    get "profile", to: "sections#profile", as: :profile
    resources :profile_submissions, only: [ :index, :update ]
    resources :launch_subscriptions, only: :index
    resources :places
  end

  post "article_comments", to: "article_comments#create", as: :article_comments
  post "petitions/volkhonka", to: "petitions#volkhonka", as: :support_volkhonka
  post "petitions/:id/support", to: "petitions#support", as: :support_petition
  get "not-found", to: "design_errors#show", as: :not_found

  resources :petition_drafts, only: [:new, :create, :edit, :update, :show] do
    get "attachment/:index", action: :attachment, on: :member, as: :attachment
  end
  resources :saved_places, only: [:create, :destroy]
  resources :saved_routes, only: [:create, :destroy]
  resources :stories, only: :show
  get "materials/:id", to: "stories#material", as: :material
  resources :places

  get "routes", to: "pages#routes", as: :walking_routes
  get "articles", to: "pages#articles", as: :articles
  get "forum", to: "pages#forum", as: :forum
  get "about", to: "pages#about", as: :about
  get "profile", to: "user_accounts#show", as: :profile
  patch "profile", to: "user_accounts#update"
  get "register", to: "user_accounts#new", as: :user_registration
  post "register", to: "user_accounts#create"
  get "login", to: "user_accounts#login_form", as: :user_login
  post "login", to: "user_accounts#login"
  delete "logout", to: "user_accounts#logout", as: :user_logout
  resources :profile_submissions, only: [ :new, :create ]

  get "map", to: "home#map", as: :memory_map

  root "home#index"
  get "*path", to: "design_errors#show"
end
