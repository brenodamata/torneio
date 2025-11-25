class AuditLog < ApplicationRecord
  # Associations
  belongs_to :tournament
  belongs_to :user, optional: true
  belongs_to :resource, polymorphic: true, optional: true

  # Validations
  validates :action, presence: true, inclusion: { in: %w[create update delete override] }
end
