class ApplicationController < ActionController::Base
    before_action :authenticate_user!
    before_action :all_gites
    around_action :switch_locale

    private 

    # Langue de la page : définie par la route (/nl, /en), sinon FR.
    def switch_locale(&action)
      I18n.with_locale(requested_locale, &action)
    end

    def requested_locale
      locale = request.path_parameters[:locale].to_s
      %w[nl en].include?(locale) ? locale : I18n.default_locale
    end
    def all_gites
      @nav_gites = Gite.select(:id, :name).order(:id)
    end
end
