require "test_helper"

class SeoCanonicalPathsTest < ActionDispatch::IntegrationTest
  test "une adresse avec une barre finale est redirigée en 301 vers l'adresse sans barre" do
    {
      "/en/" => "/en",
      "/nl/" => "/nl",
      "/about/" => "/about",
      "/gites/leshirondelles/" => "/gites/leshirondelles",
    }.each do |path, target|
      get path

      assert_response :moved_permanently
      assert_equal target, response.headers["Location"]
    end
  end

  test "la redirection garde les paramètres et ne renvoie jamais vers un autre site" do
    get "/en/?utm_source=test"
    assert_response :moved_permanently
    assert_equal "/en?utm_source=test", response.headers["Location"]

    get "//exemple.com/"
    assert_response :moved_permanently
    assert_equal "/exemple.com", response.headers["Location"]
  end

  test "HTTPS est imposé avant de retirer la barre finale et la redirection HTTPS porte HSTS" do
    app = Rails.application
    stack = app.middleware.dup
    # Rails insère SSL à cet endroit quand force_ssl est activé en production.
    stack.insert_after ActionDispatch::HostAuthorization, ActionDispatch::SSL
    requests = Rack::MockRequest.new(stack.build(app.endpoint))
    url = "http://www.fermedauwez.be/en/?utm_source=test"

    http_response = requests.get(url)
    assert_equal 301, http_response.status
    assert_equal "https://www.fermedauwez.be/en/?utm_source=test", http_response["Location"]

    https_response = requests.get(url, "HTTP_X_FORWARDED_PROTO" => "https")
    assert_equal 301, https_response.status
    assert_equal "/en?utm_source=test", https_response["Location"]
    assert_match(/\Amax-age=[1-9]\d*/, https_response["Strict-Transport-Security"])
  end

  test "la page d'accueil n'est pas redirigée" do
    get "/"

    assert_response :success
  end

  test "les traces GPX restent téléchargeables mais ne sont pas indexées" do
    get "/gpx/Ciney-5km.gpx"

    assert_response :success
    assert_equal "noindex", response.headers["X-Robots-Tag"]
  end

  test "les pages du site ne reçoivent pas de noindex" do
    get "/en"

    assert_response :success
    assert_nil response.headers["X-Robots-Tag"]
  end
end
