Rails.application.routes.draw do
  devise_for :users
  root to: "pages#home"

  # Versions NL et EN. Ajouter ici chaque page traduite, avec son slug traduit
  # (voir LocaleHelper::PAGE_PATHS et la base Notion).
  # Gîtes traduits : même liste que LocaleHelper::TRANSLATED_GITES.
  translated_gites = /leshirondelles|lhorizon|larbredevie|legrandhorizon/

  scope "nl", defaults: { locale: "nl" }, as: "nl" do
    get "/", to: "pages#home", as: :root
    get "gites/de-hele-hoeve", to: "pages#domain", as: :domain
    get "activiteiten", to: "pages#activities", as: :activities
    get "over-ons", to: "pages#about", as: :about
    get "bedrijven", to: "pages#team_buildings", as: :team_buildings
    post "bedrijven/aanvraag", to: "pages#team_building_inquiry", as: :team_building_inquiries
    get "bedrijven/bedankt", to: "pages#team_buildings_thanks", as: :team_buildings_thanks
    get "contact", to: "pages#contact", as: :contact
    post "contact", to: "pages#contact_sender"
    get "contact/bedankt", to: "pages#contact_thanks", as: :contact_thanks
    get "gites/:name", to: "gites#show", as: :gite, constraints: { name: translated_gites }
  end

  scope "en", defaults: { locale: "en" }, as: "en" do
    get "/", to: "pages#home", as: :root
    get "cottages/whole-farm", to: "pages#domain", as: :domain
    get "things-to-do", to: "pages#activities", as: :activities
    get "about", to: "pages#about", as: :about
    get "business", to: "pages#team_buildings", as: :team_buildings
    post "business/request", to: "pages#team_building_inquiry", as: :team_building_inquiries
    get "business/thank-you", to: "pages#team_buildings_thanks", as: :team_buildings_thanks
    get "contact", to: "pages#contact", as: :contact
    post "contact", to: "pages#contact_sender"
    get "contact/thank-you", to: "pages#contact_thanks", as: :contact_thanks
    get "cottages/:name", to: "gites#show", as: :gite, constraints: { name: translated_gites }
  end
  get "/domi", to: "pages#admin", as: "admin"

  get "/about", to: "pages#about"
  get "/activites", to: "pages#activities", as: :activities
  get "/entreprises", to: "pages#team_buildings", as: :team_buildings
  post "/entreprises/demande", to: "pages#team_building_inquiry", as: :team_building_inquiries
  get "/entreprises/merci", to: "pages#team_buildings_thanks", as: :team_buildings_thanks
  get "/gites/toute-la-ferme", to: "pages#domain", as: :domain

  get "/contact", to: "pages#contact"
  post "/contact", to: "pages#contact_sender"
  get "/contact/merci", to: "pages#contact_thanks", as: :contact_thanks
  match "/404", to: "errors#not_found", via: :all
  match "/422", to: "errors#unprocessable_entity", via: :all
  match "/500", to: "errors#internal_server_error", via: :all

  get "/sitemap.xml", to: "pages#sitemap", defaults: { format: :xml }, as: :sitemap

  # get "/reservation", to: "reservations#reservation"
  # post "/reservation/gites", to: "reservations#gites_reservation_sender"
  # post "/reservation/mariages", to: "reservations#mariages_reservation_sender"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  resources :home_pages, only: [:edit, :update]
  
  # Params is to give the name in the url instead of the id
  resources :gites, only: [:show, :edit, :update], param: :name 
  # patch "gites/:id/change/index", to:'gites#change_index', as:"change_index"

  # CALENDRIER ET TARIFICATION DÉSACTIVÉS : conserver ce bloc pour une future
  # réactivation des saisons, jours de la semaine, vacances et charges.
  # resources :saisons, only: %i[create destroy] do
  #   resources :days_of_weeks, only: %i[create update]
  # end
  #
  # resources :holidays, only: %i[create destroy] do
  #   resources :gite_holidays, only: %i[create update]
  # end
  #
  # resources :charges, only: %i[create destroy update]
  delete "gites/:name/delete/pictures", to: "gites#delete_pictures", as: "delete_pictures"
end
