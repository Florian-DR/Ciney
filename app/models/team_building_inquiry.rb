require "uri"

class TeamBuildingInquiry
  include ActiveModel::Model
  include ActiveModel::Attributes

  PACKAGE_OPTIONS = {
    "Journée sans hébergement" => "day",
    "Séjour avec hébergement" => "residential",
    "À définir ensemble" => "unsure",
  }.freeze

  attribute :company, :string
  attribute :contact_name, :string
  attribute :email, :string
  attribute :telephone, :string
  attribute :participants, :integer
  attribute :desired_dates, :string
  attribute :package, :string
  attribute :message, :string
  attribute :website, :string

  validates :company, :contact_name, :email, :package,
            presence: { message: :field_required }
  validates :company, :contact_name,
            length: {
              maximum: 120,
              message: :max_120,
            },
            allow_blank: true
  validates :email,
            length: {
              maximum: 254,
              message: :max_254,
            },
            format: {
              with: URI::MailTo::EMAIL_REGEXP,
              message: :email_invalid,
            },
            allow_blank: true
  validates :telephone,
            length: {
              maximum: 40,
              message: :max_40,
            },
            allow_blank: true
  validates :participants,
            numericality: {
              only_integer: true,
              message: :integer_required,
            },
            allow_nil: true
  validates :participants,
            numericality: {
              greater_than: 0,
              message: :participants_min,
            },
            allow_nil: true
  validates :participants,
            numericality: {
              less_than_or_equal_to: 100,
              message: :participants_max,
            },
            allow_nil: true
  validates :desired_dates,
            length: {
              maximum: 200,
              message: :max_200,
            },
            allow_blank: true
  validates :package,
            inclusion: {
              in: PACKAGE_OPTIONS.values,
              message: :package_invalid,
            },
            allow_blank: true
  validates :message,
            length: {
              minimum: 10,
              too_short: :message_too_short,
              maximum: 3_000,
              too_long: :message_too_long,
            },
            allow_blank: true

  def mailer_payload
    attributes.except("website")
  end

  def package_label
    self.class.package_label(package)
  end

  # Libellé de la formule dans la langue courante (config/locales/forms.*.yml).
  def self.package_label(value)
    return value unless PACKAGE_OPTIONS.value?(value)

    I18n.t("forms.packages.#{value}")
  end

  # Options du menu déroulant, dans la langue courante : { "libellé" => "valeur" }.
  def self.package_options
    PACKAGE_OPTIONS.values.to_h { |value| [package_label(value), value] }
  end
end
