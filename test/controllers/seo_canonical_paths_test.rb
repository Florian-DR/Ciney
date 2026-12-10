require "test_helper"

class SeoCanonicalPathsTest < ActionDispatch::IntegrationTest
  def location_path
    response.location.sub(%r{\Ahttps?://[^/]+}, "")
  end

  test "une adresse avec une barre finale est redirigée en 301 vers l'adresse sans barre" do
    {
      "/en/" => "/en",
      "/nl/" => "/nl",
      "/about/" => "/about",
      "/gites/leshirondelles/" => "/gites/leshirondelles",
    }.each do |path, target|
      get path

      assert_response :moved_permanently
      assert_equal target, location_path
    end
  end

  test "la redirection garde les paramètres et ne renvoie jamais vers un autre site" do
    get "/en/?utm_source=test"
    assert_equal "/en?utm_source=test", location_path

    get "//exemple.com/"
    assert_response :moved_permanently
    assert_equal "/exemple.com", location_path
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
