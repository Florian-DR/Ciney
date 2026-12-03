require "uri"

class ContactInquiry
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :name, :string
  attribute :first_name, :string
  attribute :email, :string
  attribute :telephone, :string
  attribute :message, :string
  attribute :website, :string

  validates :name, :first_name, :email, :telephone, :message,
            presence: { message: :field_required }
  validates :name, :first_name,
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

  def full_name
    [first_name, name].compact_blank.join(" ")
  end
end
