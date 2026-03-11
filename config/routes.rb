Rails.application.routes.draw do
  resources :jobs, only: [:create]

  get "/health/detailed", to: "health#detailed"
end
