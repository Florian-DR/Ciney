class ErrorsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :all_gites, only: %i[unprocessable_entity internal_server_error]

  # Page 404 aux couleurs du site. Appelée par config.exceptions_app pour toute
  # adresse inconnue : elle renvoie bien le code HTTP 404, sans redirection.
  def not_found
    render :not_found, formats: :html, status: :not_found
  end

  # Les autres erreurs gardent les pages statiques existantes de public/.
  def unprocessable_entity
    render file: Rails.public_path.join("422.html"), layout: false, status: :unprocessable_entity
  end

  def internal_server_error
    render file: Rails.public_path.join("500.html"), layout: false, status: :internal_server_error
  end

  private

  # La page 404 s'affiche dans la langue de l'adresse demandée (/nl/…, /en/…).
  def requested_locale
    request.original_fullpath[%r{\A/(nl|en)(?=/|\?|\z)}, 1] || I18n.default_locale
  end
end
