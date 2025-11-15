class User < ApplicationRecord
  has_secure_password

  # Associations
  has_many :audit_logs

  # Validations
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :role, presence: true, inclusion: { in: %w[admin scorekeeper observer] }
  validates :active, inclusion: { in: [true, false] }
end
