require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  TURBO_FRAME_HEADERS = {
    "Turbo-Frame" => "team_building_inquiry",
    "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml",
  }.freeze

  CONTACT_TURBO_FRAME_HEADERS = {
    "Turbo-Frame" => "contact_inquiry",
    "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml",
  }.freeze

  test "protects the active contact form with Turnstile" do
    get contact_path

    assert_response :success
    assert_select "turbo-frame#contact_inquiry", count: 1
    assert_select "form.contact-form[novalidate]", count: 1
    assert_select(
      "[data-controller='turnstile'][data-turnstile-action-value='contact_inquiry']",
      count: 1,
    )
    assert_select ".contact-form__required-note", text: "* Champs obligatoires", count: 1
    assert_select "label[for='contact_inquiry_name']", text: "Nom *"
    assert_select "label[for='contact_inquiry_first_name']", text: "Prénom *"
    assert_select "label[for='contact_inquiry_email']", text: "E-mail *"
    assert_select "label[for='contact_inquiry_telephone']", text: "Téléphone *"
    assert_select "label[for='contact_inquiry_message']", text: "Votre message *"
  end

  test "shows inline errors for an invalid contact inquiry" do
    post contact_path, params: {
      contact_inquiry: valid_contact_params.merge(email: "adresse incorrecte", message: "Court"),
    }, headers: CONTACT_TURBO_FRAME_HEADERS

    assert_response :unprocessable_entity
    assert_select "turbo-frame#contact_inquiry", count: 1
    assert_select ".contact-form-errors", text: /Corrigez les champs/
    assert_select ".contact-form__field-errors", text: /adresse e-mail valide/
    assert_select "input[aria-invalid='true']"
  end

  test "sends a protected contact inquiry and replaces the form with its confirmation" do
    success = FormSubmissionGuard::Result.new(success?: true)
    guard = Object.new
    guard.define_singleton_method(:call) { success }

    FormSubmissionGuard.stub(:new, ->(**arguments) {
      assert_equal "contact", arguments[:key]
      assert_equal "contact_inquiry", arguments[:action]
      guard
    }) do
      assert_emails 1 do
        post contact_path, params: {
          contact_inquiry: valid_contact_params,
        }, headers: CONTACT_TURBO_FRAME_HEADERS
      end
    end

    assert_response :success
    assert_select "turbo-frame#contact_inquiry" do
      assert_select ".contact-form-success", text: /récapitulatif/
      assert_select "input[name='contact_inquiry[name]'][value='Dupont']", count: 0
    end
  end

  test "silently ignores a contact bot caught by the honeypot" do
    assert_no_emails do
      post contact_path, params: {
        contact_inquiry: valid_contact_params.merge(website: "https://spam.example"),
      }
    end

    assert_redirected_to contact_path(anchor: "demande")
    assert_includes flash[:notice], "message est bien arrivé"
  end

  test "takes the contact submission locale from the route instead of the query string" do
    inquiry = valid_contact_params.merge(website: "https://spam.example")

    assert_no_emails do
      post contact_path(locale: "nl"), params: { contact_inquiry: inquiry }
    end

    assert_redirected_to contact_path(anchor: "demande")
    assert_includes flash[:notice], "message est bien arrivé"
  end

  test "uses server-side validation so inline errors can be displayed" do
    get team_buildings_path

    assert_response :success
    assert_select "turbo-frame#team_building_inquiry", count: 1
    assert_select(
      "form.team-building-form[novalidate][action='#{team_building_inquiries_path(anchor: 'demande')}']",
      count: 1,
    )
    assert_select(
      "[data-controller='turnstile'][data-turnstile-action-value='team_building_inquiry']",
      count: 1,
    )
    assert_select "input[name='team_building_inquiry[telephone]'][required]", count: 0
    assert_select "input[name='team_building_inquiry[participants]'][required]", count: 0
    assert_select "input[name='team_building_inquiry[desired_dates]'][required]", count: 0
    assert_select "textarea[name='team_building_inquiry[message]'][required]", count: 0
    assert_select "a.team-building-turnkey__link[href='#demande']", text: /Je lance mon projet/
    assert_select ".team-building-form__required-note", text: "* Champs obligatoires", count: 1
    assert_select "label[for='team_building_inquiry_company']", text: /\*$/
    assert_select "label[for='team_building_inquiry_contact_name']", text: /\*$/
    assert_select "label[for='team_building_inquiry_email']", text: /\*$/
    assert_select "label[for='team_building_inquiry_package']", text: /\*$/
    assert_select "label", text: /\(facultatif\)/, count: 0
    assert_select(
      "input[name='team_building_inquiry[desired_dates]'][placeholder='Ex. septembre #{Date.current.next_year.year}']",
      count: 1,
    )
  end

  test "shows precise field errors next to an invalid team-building inquiry" do
    post team_building_inquiries_path, params: {
      team_building_inquiry: {
        company: "Atelier Condroz",
        contact_name: "Marie Dupont",
        email: "adresse incorrecte",
        telephone: "+32 470 12 34 56",
        participants: 101,
        desired_dates: "Septembre",
        package: "inconnue",
        message: "Court",
        website: "",
      },
    }, headers: TURBO_FRAME_HEADERS

    assert_response :unprocessable_entity
    assert_equal "text/html", response.media_type
    assert_select "turbo-frame#team_building_inquiry", count: 1
    assert_select ".team-building-form-errors", text: /Corrigez les champs/
    assert_select ".team-building-form__field-errors", text: /adresse e-mail valide/
    assert_select ".team-building-form__field-errors", text: /dépasser 100/
    assert_select "input[aria-invalid='true']"
  end

  test "offers direct email contact when form protection rejects a request" do
    rejection = FormSubmissionGuard::Result.new(
      success?: false,
      message: "La vérification anti-spam n’a pas pu être validée.",
    )
    guard = Object.new
    guard.define_singleton_method(:call) { rejection }

    FormSubmissionGuard.stub(:new, ->(**_arguments) { guard }) do
      post team_building_inquiries_path, params: {
        team_building_inquiry: valid_inquiry_params,
      }, headers: TURBO_FRAME_HEADERS
    end

    assert_response :unprocessable_entity
    assert_select ".team-building-form-errors", text: /vérification anti-spam/
    assert_select(
      ".team-building-form-errors a[href='mailto:#{ENV.fetch('GMAIL_ADDRESS')}']",
      text: ENV.fetch("GMAIL_ADDRESS"),
    )
  end

  test "returns an in-frame success without navigating away from the page" do
    success = FormSubmissionGuard::Result.new(success?: true)
    guard = Object.new
    guard.define_singleton_method(:call) { success }

    FormSubmissionGuard.stub(:new, ->(**_arguments) { guard }) do
      assert_emails 1 do
        post team_building_inquiries_path, params: {
          team_building_inquiry: valid_inquiry_params,
        }, headers: TURBO_FRAME_HEADERS
      end
    end

    assert_response :success
    assert_select "turbo-frame#team_building_inquiry" do
      assert_select ".team-building-form-success", text: /récapitulatif/
      assert_select "input[name='team_building_inquiry[company]'][value='Atelier Condroz']", count: 0
    end
  end

  test "ignore silencieusement un robot qui remplit le champ piège et n’envoie aucun e-mail" do
    params = valid_inquiry_params.merge(website: "https://spam.example")

    assert_no_emails do
      post team_building_inquiries_path, params: {
        team_building_inquiry: params,
      }
    end

    assert_redirected_to team_buildings_path(anchor: "demande")
    assert_includes flash[:notice], "Votre projet est bien arrivé"
  end

  test "affiche une erreur et l’adresse directe quand l’envoi de l’e-mail échoue" do
    success = FormSubmissionGuard::Result.new(success?: true)
    guard = Object.new
    guard.define_singleton_method(:call) { success }
    failing_mail = Object.new
    failing_mail.define_singleton_method(:team_building_inquiry_mailer) { self }
    failing_mail.define_singleton_method(:deliver_now) { raise Net::SMTPFatalError, "refus SMTP" }

    FormSubmissionGuard.stub(:new, ->(**_arguments) { guard }) do
      CineyMailer.stub(:with, failing_mail) do
        post team_building_inquiries_path, params: {
          team_building_inquiry: valid_inquiry_params,
        }, headers: TURBO_FRAME_HEADERS
      end
    end

    assert_response :service_unavailable
    assert_select ".team-building-form-errors", text: /problème technique/
    assert_select(
      ".team-building-form-errors a[href='mailto:#{ENV.fetch('GMAIL_ADDRESS')}']",
      text: ENV.fetch("GMAIL_ADDRESS"),
    )
  end

  test "redirige après un envoi classique pour éviter un second envoi au rechargement" do
    success = FormSubmissionGuard::Result.new(success?: true)
    guard = Object.new
    guard.define_singleton_method(:call) { success }

    FormSubmissionGuard.stub(:new, ->(**_arguments) { guard }) do
      assert_emails 1 do
        post team_building_inquiries_path, params: {
          team_building_inquiry: valid_inquiry_params,
        }
      end
    end

    assert_redirected_to team_buildings_path(anchor: "demande")
    assert_includes flash[:notice], "récapitulatif"
  end

  private

  def valid_contact_params
    {
      name: "Dupont",
      first_name: "Marie",
      email: "marie@example.com",
      telephone: "+32 470 12 34 56",
      message: "Bonjour, je souhaite obtenir davantage d’informations.",
      website: "",
    }
  end

  def valid_inquiry_params
    {
      company: "Atelier Condroz",
      contact_name: "Marie Dupont",
      email: "marie@example.com",
      telephone: "+32 470 12 34 56",
      participants: 18,
      desired_dates: "Septembre 2026",
      package: "residential",
      message: "Nous souhaitons réunir notre équipe pendant deux jours.",
      website: "",
    }
  end
end
