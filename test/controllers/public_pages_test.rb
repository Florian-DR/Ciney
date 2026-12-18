require "test_helper"

class PublicPagesTest < ActionDispatch::IntegrationTest
  setup do
    @gites = [
      create_gite(name: "Les Hirondelles"),
      create_gite(name: "L'Horizon"),
      create_gite(name: "L'Arbre de Vie"),
      create_gite(name: "Le Grand Gîte"),
      create_gite(name: "Toute la Ferme", capacity: 25, rooms: 10, sanitary: 9),
    ]
  end

  test "les principales pages publiques restent accessibles sans connexion" do
    {
      root_path => "La Ferme d",
      about_path => "La Ferme d",
      activities_path => "activit",
      team_buildings_path => "séjours professionnels",
      contact_path => "Contact",
    }.each do |path, expected_text|
      get path

      assert_response :success
      assert_includes response.body.downcase, expected_text.downcase,
        "La page #{path} doit afficher son contenu public"
    end
  end

  test "la page À propos affiche le contenu et les liens de langue de son URL" do
    about_pages = {
      "fr" => ["/about", "fr-BE", "Une vieille ferme, de nouvelles histoires"],
      "nl" => ["/nl/over-ons", "nl", "Een oude hoeve, nieuwe verhalen"],
      "en" => ["/en/about", "en", "An old farm, new stories"],
    }

    about_pages.each do |locale, (path, html_lang, heading)|
      get path

      assert_response :success
      assert_select "html[lang='#{html_lang}']", count: 1
      assert_select ".about-hero h1", text: heading, count: 1
      assert_select ".about-history__grid figure img", count: 1

      assert_select ".desktop-nav .language-switcher summary span", text: locale.upcase, count: 1
      assert_select ".phone-nav > .language-switcher summary .fa-globe", count: 1

      assert_select ".language-switcher", count: 2 do |switchers|
        switchers.each do |switcher|
          assert_select switcher, "a", count: 2
          about_pages.except(locale).each do |alternate, (alternate_path, _)|
            assert_select switcher, "a[hreflang='#{alternate}'][href='#{alternate_path}']",
              text: alternate.upcase, count: 1
          end
        end
      end
    end
  end

  test "le sitemap contient toutes les pages publiques et tous les gîtes, mais pas l’administration" do
    get sitemap_path

    assert_response :success
    assert_equal "application/xml", response.media_type
    [root_path, about_path, contact_path, activities_path, team_buildings_path].each do |path|
      assert_includes response.body, "#{ApplicationHelper::SEO_SITE_URL}#{path}"
    end
    @gites.each do |gite|
      assert_includes response.body, "#{ApplicationHelper::SEO_SITE_URL}#{gite_path(gite)}"
    end
    assert_not_includes response.body, admin_path
    assert_not_includes response.body, new_user_session_path
  end

  test "la page Contact affiche une carte OpenStreetMap et un lien d'itinéraire, sans Google Maps intégré" do
    {
      "/contact" => "Itinéraire",
      "/nl/contact" => "Route plannen",
      "/en/contact" => "Get directions",
    }.each do |path, directions|
      get path

      assert_response :success
      assert_select ".osm-map[data-controller='osm-map'][data-osm-map-lat-value='50.2797711'][data-osm-map-lng-value='5.1338991']", count: 1
      assert_select "a.osm-map__directions[href='https://www.google.com/maps/dir/?api=1&destination=50.2797711,5.1338991']", text: /#{directions}/, count: 1
      assert_select "iframe[src*='google.com/maps']", count: 0
    end
  end

  test "le menu ne présente que les trois gîtes, Le Grand Horizon reste dans le footer" do
    grand_horizon = create_gite(name: "Le Grand Horizon")

    get root_path

    assert_response :success
    assert_select ".desktop-nav .sub-div a", count: 4
    assert_select ".desktop-nav a[href='#{gite_path(grand_horizon)}']", count: 0
    assert_select ".phone-nav a[href='#{gite_path(grand_horizon)}']", count: 0
    assert_select ".site-footer a[href='#{gite_path(grand_horizon)}']", count: 1
  end

  test "le sitemap ne publie pas de date de modification" do
    get sitemap_path

    assert_response :success
    assert_not_includes response.body, "<lastmod>"
  end

  test "les pages de remerciement existent dans les trois langues et ne sont pas indexées" do
    {
      "/contact/merci" => "Merci, votre message est bien arrivé",
      "/nl/contact/bedankt" => "Bedankt, je bericht is goed aangekomen",
      "/en/contact/thank-you" => "Thank you, your message has arrived",
      "/entreprises/merci" => "Merci, votre projet est entre de bonnes mains",
      "/nl/bedrijven/bedankt" => "Bedankt, je project is in goede handen",
      "/en/business/thank-you" => "Thank you, your project is in good hands",
    }.each do |path, heading|
      get path

      assert_response :success
      assert_select "h1", text: heading, count: 1
      assert_select "meta[name='robots'][content='noindex, follow']", count: 1
      assert_select "link[rel='alternate'][hreflang]", count: 0
      assert_select ".thanks-steps li", count: 3
      assert_select "[data-controller='lead-tracking']", count: 1
    end

    get "/contact/merci"
    assert_select ".thanks-instagram a[href='https://instagram.com/fermedauwez']", minimum: 1
    assert_select ".thanks-card[href='/activites']", count: 1
    assert_select ".language-switcher a[href='/nl/contact/bedankt']", minimum: 1

    get "/entreprises/merci"
    assert_select ".thanks-instagram", count: 0
    assert_select ".thanks-card[href='/gites/toute-la-ferme']", count: 1

    get sitemap_path
    assert_not_includes response.body, "merci"
    assert_not_includes response.body, "bedankt"
  end

  test "une page de gîte publie des données structurées avec sa capacité" do
    gite = @gites.second

    get gite_path(gite)

    structured_data = JSON.parse(
      css_select("script[type='application/ld+json']").first.text,
    )
    accommodation = structured_data.fetch("@graph").find do |item|
      item["@type"] == "Accommodation"
    end

    assert_equal gite.name, accommodation.fetch("name")
    assert_equal gite.capacity, accommodation.dig("occupancy", "maxValue")
    assert_equal gite.rooms, accommodation.fetch("numberOfBedrooms")
  end

  test "le footer ne présente le domaine complet qu'une seule fois" do
    get root_path

    assert_select "footer .site-footer__nav" do
      assert_select "a", text: "Domaine en exclusivité", count: 1
      assert_select "a", text: "Toute la Ferme", count: 0
    end
  end

  test "l'accueil présente uniquement les trois gîtes principaux avec leurs données" do
    @gites.first.update!(capacity: 15, rooms: 6)
    @gites.second.update!(capacity: 6, rooms: 2)
    @gites.third.update!(capacity: 4, rooms: 2)
    @gites.fourth.update!(name: "Le Grand Horizon")

    get root_path

    assert_response :success
    assert_select "#gites .home-gite-card", count: 3

    [
      [@gites.first, "Grands groupes, convivialité et feu de bois", "accueil_gite_hirondelles"],
      [@gites.second, "Terrasse panoramique et vue sur le Condroz", "accueil_gite_horizon"],
      [@gites.third, "Plain-pied et accessibilité PMR", "accueil_gite_arbre_de_vie"],
    ].each do |gite, feature, analytics_location|
      assert_select "#gites .home-gite-card" do |cards|
        card = cards.find { |node| node.text.include?(gite.name) }
        assert card, "Une carte doit présenter #{gite.name}"
        assert_includes card.text, "#{gite.capacity} personnes"
        assert_includes card.text, "#{gite.rooms} chambres"
        assert_includes card.text, feature
        assert_select card, "a[href='#{gite_path(gite)}']", count: 1
        assert_select card, "a[data-action='click->analytics-consent#trackCta'][data-analytics-consent-emplacement-param='#{analytics_location}']", count: 1
      end
    end

    assert_select "#gites", text: /Le Grand Horizon/, count: 0
    assert_select "#gites", text: /Toute la Ferme/, count: 0
  end

  test "l'accueil présente le domaine en exclusivité avec ses données et son lien" do
    get root_path

    assert_response :success
    assert_select ".home-domain", count: 1 do
      assert_select "h2", text: "Le domaine en exclusivité", count: 1
      assert_select ".home-domain__facts", text: /25 personnes/, count: 1
      assert_select ".home-domain__facts", text: /10 chambres/, count: 1
      assert_select ".home-domain__benefits", text: /Piscines et sauna privatisés/, count: 1
      assert_select ".home-domain__benefits", text: /Grange et mezzanine en accès exclusif/, count: 1
      assert_select ".home-domain__benefits", text: /Cuisine adaptée aux groupes/, count: 1
      assert_select ".home-domain__benefits", text: /Jardin et extérieurs réservés/, count: 1
      assert_select "a[href='#{domain_path}']", text: /Découvrir toute la ferme/, count: 1
      assert_select "a[data-action='click->analytics-consent#trackCta'][data-analytics-consent-emplacement-param='accueil_domaine_exclusivite']", count: 1
      assert_select "img[alt='Famille et amis réunis dans le jardin de la Ferme d’Auwez']", count: 1
    end
  end

  test "l'accueil présente les séjours professionnels et renvoie au début de leur page" do
    get root_path

    assert_response :success
    assert_select ".home-professional", count: 1 do
      assert_select "h2", text: "Séjours professionnels & bien-être", count: 1
      assert_select ".home-professional__capacity", text: /25 personnes dans 10 chambres/, count: 1
      assert_select ".home-professional__uses", text: /réunions, formations, ateliers et pratiques de bien-être/, count: 1
      assert_select ".home-professional__uses", text: /journée sans hébergement/, count: 1
      assert_select ".home-professional__uses", text: /restauration et les activités/, count: 1
      assert_select "a[href='#{team_buildings_path}']", text: /Découvrir les séjours professionnels/, count: 1
      assert_select "a[data-action='click->analytics-consent#trackCta'][data-analytics-consent-emplacement-param='accueil_sejours_professionnels']", count: 1
      assert_select "img[alt='Salle polyvalente de la Ferme d’Auwez aménagée pour une réunion']", count: 1
    end
  end

  test "l'accueil met les piscines et le sauna partagés au premier plan" do
    get root_path

    assert_response :success
    assert_select ".home-amenities", count: 1 do
      assert_select "h2", text: "Les plus du domaine", count: 1
      assert_select "h3", text: "Piscine intérieure", count: 1
      assert_select "h3", text: "Piscine extérieure", count: 1
      assert_select "h3", text: "Sauna", count: 1
      assert_select ".home-amenities__shared", text: /partagés entre les hôtes des trois gîtes/, count: 1
      assert_select ".home-amenities__secondary", text: /Vaste jardin/, count: 1
      assert_select ".home-amenities__secondary", text: /Bornes de recharge/, count: 1
      assert_select "img[alt='Piscine intérieure de la Ferme d’Auwez']", count: 1
      assert_select "img[alt='Piscine extérieure avec vue sur la campagne du Condroz']", count: 1
    end
  end

  test "l'accueil donne un aperçu des activités avant les témoignages" do
    get root_path

    assert_response :success
    assert_select ".home-activities", count: 1 do
      assert_select "h2", text: "Explorer les environs", count: 1
      assert_select ".home-activities__themes", text: /Balades et grand air/, count: 1
      assert_select ".home-activities__themes", text: /Parcours vélo/, count: 1
      assert_select ".home-activities__themes", text: /Découvertes culturelles/, count: 1
      assert_select ".home-activities__themes", text: /Escapades gourmandes/, count: 1
      assert_select "a[href='#{activities_path}']", text: /Découvrir les activités de la région/, count: 1
      assert_select "a[data-action='click->analytics-consent#trackCta'][data-analytics-consent-emplacement-param='accueil_activites']", count: 1
      assert_select "img[alt='Sentier dans une prairie du Condroz au coucher du soleil']", count: 1
    end

    assert_operator response.body.index("home-activities"), :<,
      response.body.index("home-testimonials")
    assert_select "h2", text: "Un cadre pensé pour votre confort", count: 0
  end

  test "l'accueil conserve les deux témoignages et termine par la réservation" do
    get root_path

    assert_response :success
    assert_select ".home-testimonial", count: 2
    assert_select ".home-testimonial", text: /Charles dW\./, count: 1
    assert_select ".home-testimonial", text: /Christophe G\./, count: 1
    assert_select ".home-testimonial .home-testimonial__stars", count: 2 do
      assert_select "img[src*='star']", count: 10
    end

    assert_select ".home-final-cta", count: 1 do
      assert_select "a.home-final-cta__booking[href^='https://bookingengine.mylighthouse.com/']", count: 1
      assert_select "a[data-action='click->analytics-consent#trackReservation'][data-analytics-consent-emplacement-param='accueil_cta_final']", count: 1
      assert_select "a.home-final-cta__contact[href='#{contact_path}']", count: 1
      assert_select "a.home-final-cta__contact[data-action='click->analytics-consent#trackCta'][data-analytics-consent-emplacement-param='accueil_contact_final']", count: 1
    end

    assert_operator response.body.index("home-testimonials"), :<,
      response.body.index("home-final-cta")
  end

  test "la page de connexion demande aux moteurs de recherche de ne pas l’indexer" do
    get new_user_session_path

    assert_response :success
    assert_select "meta[name='robots'][content='noindex, nofollow']", count: 1
    assert_select "link[rel='canonical']", count: 0
  end
end
