# Règles SEO appliquées avant la distribution des fichiers statiques de public/ :
# - une adresse qui finit par « / » (ex. /en/, /gites/lhorizon/) est redirigée
#   en 301 vers la même adresse sans la barre finale, pour que Google ne voie
#   qu'une version de chaque page ;
# - les traces GPX de la page Activités (public/gpx) restent téléchargeables
#   mais portent un en-tête « X-Robots-Tag: noindex » pour ne pas être indexées.
class SeoCanonicalPaths
  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)
    path = request.path_info

    if (request.get? || request.head?) && path.length > 1 && path.end_with?("/")
      # Retire aussi les barres en double au début : « //exemple.com/ » ne doit
      # jamais devenir une redirection vers un autre site.
      location = "/#{path.gsub(%r{\A/+|/+\z}, "")}"
      location += "?#{request.query_string}" unless request.query_string.empty?
      return [301, { "Location" => location, "Content-Type" => "text/html; charset=utf-8" }, []]
    end

    status, headers, body = @app.call(env)
    headers["X-Robots-Tag"] = "noindex" if path.downcase.end_with?(".gpx")
    [status, headers, body]
  end
end
