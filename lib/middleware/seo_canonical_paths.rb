# Règles SEO appliquées avant la distribution des fichiers statiques de public/ :
# - une adresse qui finit par « / » (ex. /en/, /gites/lhorizon/) est redirigée
#   en 301 vers la même adresse sans la barre finale, pour que Google ne voie
#   qu'une version de chaque page ;
# - les traces GPX de la page Activités (public/gpx) restent téléchargeables
#   mais portent un en-tête « X-Robots-Tag: noindex » pour ne pas être indexées.
class SeoCanonicalPaths
  # En HTTP, seule la redirection de Rails doit répondre. En HTTPS, SSL doit
  # envelopper la réponse du middleware SEO pour y ajouter HSTS.
  class BeforeSSL
    def initialize(app)
      @app = app
    end

    def call(env)
      request = Rack::Request.new(env)
      return @app.call(env) if request.ssl?

      path = SeoCanonicalPaths.redirect_path(request)
      env = env.merge("PATH_INFO" => path) if path
      @app.call(env)
    end
  end

  def self.redirect_path(request)
    path = request.path_info
    return unless (request.get? || request.head?) && path.length > 1 && path.end_with?("/")

    # « //exemple.com/ » ne doit jamais devenir une redirection vers un autre site.
    "/#{path.gsub(%r{\A/+|/+\z}, "")}"
  end

  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)
    location = self.class.redirect_path(request)
    if location
      location += "?#{request.query_string}" unless request.query_string.empty?
      return [301, { "Location" => location, "Content-Type" => "text/html; charset=utf-8" }, []]
    end

    gpx = request.path_info.downcase.end_with?(".gpx")
    status, headers, body = @app.call(env)
    headers["X-Robots-Tag"] = "noindex" if gpx
    [status, headers, body]
  end
end
