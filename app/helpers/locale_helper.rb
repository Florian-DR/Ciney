# Site multilingue : FR à la racine, NL sous /nl, EN sous /en.
#
# PAGE_PATHS est la table de correspondance unique : elle génère les balises
# hreflang, le sélecteur de langue, les liens du menu et du footer, et le sitemap.
# Quand une page est traduite : ajouter sa langue ici, ajouter la route dans
# config/routes.rb et créer la vue <page>.nl.html.erb / <page>.en.html.erb.
# Une langue absente ici n'apparaît ni dans les hreflang ni dans le sitemap.
module LocaleHelper
  SITE_LOCALES = %w[fr nl en].freeze

  LOCALE_NAMES = { "fr" => "Français", "nl" => "Nederlands", "en" => "English" }.freeze
  HTML_LANG = { "fr" => "fr-BE", "nl" => "nl", "en" => "en" }.freeze
  OG_LOCALES = { "fr" => "fr_BE", "nl" => "nl_BE", "en" => "en_GB" }.freeze

  # Langue d'ouverture du moteur Lighthouse. Le FR reste en fr-FR comme
  # aujourd'hui ; fr-BE, nl-BE et en-GB sont à vérifier en testant le lien.
  LIGHTHOUSE_URL = "https://bookingengine.mylighthouse.com/la-ferme-dauwez-Ciney".freeze
  LIGHTHOUSE_LANGUAGES = { "fr" => "fr-FR", "nl" => "nl-BE", "en" => "en-GB" }.freeze

  # Clé = action de PagesController. URL prévues pour les pages pas encore
  # traduites (voir la base Notion) en commentaire.
  PAGE_PATHS = {
    "home" => { "fr" => "/", "nl" => "/nl", "en" => "/en" },
    "about" => { "fr" => "/about", "nl" => "/nl/over-ons", "en" => "/en/about" },
    "contact" => { "fr" => "/contact", "nl" => "/nl/contact", "en" => "/en/contact" },
    "activities" => { "fr" => "/activites", "nl" => "/nl/activiteiten", "en" => "/en/things-to-do" },
    "team_buildings" => { "fr" => "/entreprises", "nl" => "/nl/bedrijven", "en" => "/en/business" },
    "domain" => { "fr" => "/gites/toute-la-ferme", "nl" => "/nl/gites/de-hele-hoeve", "en" => "/en/cottages/whole-farm" },
  }.freeze

  # Pages de remerciement après un formulaire : traduites, mais hors sitemap
  # et non indexées (voir ApplicationHelper#seo_indexable_page?).
  THANK_YOU_PATHS = {
    "contact_thanks" => { "fr" => "/contact/merci", "nl" => "/nl/contact/bedankt", "en" => "/en/contact/thank-you" },
    "team_buildings_thanks" => { "fr" => "/entreprises/merci", "nl" => "/nl/bedrijven/bedankt", "en" => "/en/business/thank-you" },
  }.freeze

  LOCALIZED_PATHS = PAGE_PATHS.merge(THANK_YOU_PATHS).freeze

  # Adresse d'envoi du formulaire Séjours professionnels, par langue (voir config/routes.rb).
  TEAM_BUILDING_POST_PATHS = { "fr" => "/entreprises/demande", "nl" => "/nl/bedrijven/aanvraag", "en" => "/en/business/request" }.freeze

  # Pages gîtes : préfixe par langue, et gîtes déjà traduits (slug = Gite#to_param).
  # « toute-la-ferme » (Domaine en exclusivité) aura ses propres slugs traduits.
  GITE_PATH_PREFIXES = { "fr" => "/gites", "nl" => "/nl/gites", "en" => "/en/cottages" }.freeze
  TRANSLATED_GITES = %w[leshirondelles lhorizon larbredevie legrandhorizon].freeze

  def current_locale
    I18n.locale.to_s
  end

  # Chemin d'une page dans la langue courante, ou en FR si elle n'est pas encore traduite.
  def localized_path(key)
    paths = LOCALIZED_PATHS.fetch(key)
    paths[current_locale] || paths.fetch("fr")
  end

  def localized_gite_path(gite)
    LocaleHelper.gite_alternates(gite).fetch(current_locale) { LocaleHelper.gite_alternates(gite).fetch("fr") }
  end

  # { "fr" => "/gites/lhorizon", "nl" => "/nl/gites/lhorizon", … } ; FR seul si pas encore traduit.
  # Accepte un gîte ou directement son slug ("lhorizon").
  def self.gite_alternates(gite)
    slug = gite.to_param
    locales = TRANSLATED_GITES.include?(slug) ? SITE_LOCALES : %w[fr]
    locales.to_h { |locale| [locale, "#{GITE_PATH_PREFIXES.fetch(locale)}/#{slug}"] }
  end

  def lighthouse_url(room: nil)
    params = { language: LIGHTHOUSE_LANGUAGES.fetch(current_locale) }
    params[:room] = room if room
    "#{LIGHTHOUSE_URL}?#{params.to_query}"
  end

  # Versions existantes de la page affichée : { "fr" => "/…", "nl" => "/nl/…" }.
  def page_alternates
    @page_alternates ||=
      if controller_name == "pages" && LOCALIZED_PATHS.key?(action_name)
        LOCALIZED_PATHS[action_name]
      elsif controller_name == "gites" && action_name == "show" && @gite
        LocaleHelper.gite_alternates(@gite)
      else
        {}
      end
  end

  # Balises hreflang : seulement si la page existe dans au moins deux langues.
  def hreflang_tags
    return "".html_safe if page_alternates.size < 2
    return "".html_safe if controller_name == "pages" && THANK_YOU_PATHS.key?(action_name)

    tags = page_alternates.map do |locale, path|
      tag.link(rel: "alternate", hreflang: locale, href: absolute_site_url(path))
    end
    tags << tag.link(rel: "alternate", hreflang: "x-default", href: absolute_site_url(page_alternates.fetch("fr")))
    safe_join(tags, "\n    ")
  end

  def og_locale_alternates
    page_alternates.keys.reject { |locale| locale == current_locale }.map { |locale| OG_LOCALES.fetch(locale) }
  end

  # Sélecteur : même page dans l'autre langue, sinon l'accueil de cette langue.
  def language_switcher_links
    SITE_LOCALES.map do |locale|
      {
        locale: locale,
        name: LOCALE_NAMES.fetch(locale),
        path: page_alternates[locale] || PAGE_PATHS.fetch("home").fetch(locale),
        current: locale == current_locale,
      }
    end
  end

  def absolute_site_url(path)
    "#{ApplicationHelper::SEO_SITE_URL}#{path}"
  end
end
