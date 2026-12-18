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

  test "HTTP avec ou sans barre finale atteint la page HTTPS en une seule redirection" do
    requests = requests_with_ssl
    target = "https://www.fermedauwez.be/en?utm_source=test"
    ["/en/", "/en"].each do |path|
      redirect = requests.get("http://www.fermedauwez.be#{path}?utm_source=test")
      assert_equal 301, redirect.status
      assert_equal target, redirect["Location"]
    end

    assert_equal 200, requests.get(target).status
  end

  test "la redirection HTTPS derrière le proxy conserve HSTS et les paramètres" do
    url = "http://www.fermedauwez.be/en/?utm_source=test"

    https_response = requests_with_ssl.get(url, "HTTP_X_FORWARDED_PROTO" => "https")
    assert_equal 301, https_response.status
    assert_equal "/en?utm_source=test", https_response["Location"]
    assert_match(/\Amax-age=[1-9]\d*/, https_response["Strict-Transport-Security"])
  end

  test "la redirection SSL normalise HEAD sur le même domaine et préserve le chemin des POST" do
    requests = requests_with_ssl
    head_response = requests.head("http://www.fermedauwez.be//exemple.com/")
    assert_equal 301, head_response.status
    assert_equal "https://www.fermedauwez.be/exemple.com", head_response["Location"]

    post_response = requests.post("http://www.fermedauwez.be/en/")
    assert_equal "https://www.fermedauwez.be/en/", post_response["Location"]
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

  private

  def requests_with_ssl
    app = Rails.application
    stack = app.middleware.dup
    # Reproduit la pile de production avec force_ssl activé.
    stack.insert_after ActionDispatch::HostAuthorization, ActionDispatch::SSL
    stack.insert_before ActionDispatch::SSL, SeoCanonicalPaths::BeforeSSL
    pipeline = stack.build(app.endpoint)
    # La pile est appelée directement, sans l'initialisation habituelle de Rails::Engine.
    Rack::MockRequest.new(->(env) { pipeline.call(env.merge(app.env_config)) })
  end
end
