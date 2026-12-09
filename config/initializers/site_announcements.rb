Rails.configuration.x.site_announcements = Rails.application.config_for(:site_announcements).fetch(:messages, [])
