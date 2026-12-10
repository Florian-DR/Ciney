require_relative "boot"

require "rails/all"
require_relative "../lib/middleware/seo_canonical_paths"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Ciney
  class Application < Rails::Application
    # Redirection des adresses avec « / » final et noindex des fichiers GPX (lib/middleware).
    # En tête de pile : ActionDispatch::Static n'existe que si les fichiers publics sont servis par Rails.
    config.middleware.insert_before 0, SeoCanonicalPaths

    config.generators do |generate|
      generate.assets false
      generate.helper false
      generate.test_framework :test_unit, fixture: false
    end

    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0
    # Site en trois langues : FR (par défaut, à la racine), NL sous /nl, EN sous /en.
    # Les textes manquants retombent sur l'anglais, comme avant (messages Rails et gems).
    config.i18n.available_locales = %i[fr nl en]
    config.i18n.default_locale = :fr
    config.i18n.fallbacks = [:en]

    # Page 404 personnalisée (ErrorsController#not_found) au lieu de public/404.html.
    config.exceptions_app = routes

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
