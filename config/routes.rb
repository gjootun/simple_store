Rails.application.routes.draw do
  devise_for :users
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  # Storefront
  root "products#index"
  resources :products, only: %i[index show]
  resources :categories, only: :show

  # Shopping cart (kept in the session)
  resource :cart, only: :show
  resources :cart_items, only: %i[create update destroy]

  # Checkout and orders
  resource :checkout, only: %i[new create]
  resources :orders, only: %i[index show] do
    member do
      post :pay
      get :payment_success
    end
  end

  # Editable content pages (features 1.4)
  get "about", to: "pages#show", defaults: { slug: "about" }, as: :about
  get "contact", to: "pages#show", defaults: { slug: "contact" }, as: :contact

  get "up" => "rails/health#show", as: :rails_health_check
end
