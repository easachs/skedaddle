# frozen_string_literal: true

Rails.application.routes.draw do
  root 'home#show'

  # users
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }
  ActiveAdmin.routes(self)

  # searching
  resources :suggestions, only: :show
  resource :forecast, only: :show

  # trips
  resources :itineraries, except: :edit do
    resources :places, only: %i[create update destroy]
    resources :stops, only: %i[create update destroy]
    resources :packing_items, only: %i[create update destroy]
    resources :summaries, only: :create
    resources :memberships, only: :destroy
    resource :schedule, only: :update
    resource :share, only: %i[create update destroy]
  end
  resources :shared_trips, path: 'shared', param: :token, only: :show do
    post :join, on: :member
    post :copy, on: :member
  end

  # stripe
  post 'checkout', to: 'stripe#checkout'
  post 'cancel', to: 'stripe#cancel'
  post 'resub', to: 'stripe#resub'
  post 'webhooks', to: 'webhooks#receive'

  # posts
  resources :posts, only: %i[index show] do
    resources :comments, only: %i[create destroy]
  end

  # contact
  get 'contact', to: 'contact#new'
  post 'contact', to: 'contact#create'
  get 'received', to: 'contact#received'

  # errors
  get '/404', to: 'errors#not_found'
  get '/422', to: 'errors#unprocessable'
  get '/500', to: 'errors#internal_error'
end
