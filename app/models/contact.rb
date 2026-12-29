class Contact < ApplicationRecord
  belongs_to :account
  belongs_to :organization, optional: true

  validates :first_name, :last_name, presence: true
  validate :organization_must_belong_to_account, if: :organization_id

  include SoftDelete

  scope :order_by_name, -> { order(:last_name, :first_name) }

  scope :search,
        ->(query) {
          if query.present?
            left_joins(:organization).where(
              'contacts.first_name ILIKE :query OR
               contacts.last_name  ILIKE :query OR
               contacts.email      ILIKE :query OR
               organizations.name  ILIKE :query',
              query: "%#{query}%",
            )
          else
            all
          end
        }

  def name
    "#{last_name}, #{first_name}"
  end

  private

  # Prevent linking a contact to an organization of another account
  def organization_must_belong_to_account
    return if account&.organizations&.exists?(organization_id)

    errors.add(:organization_id, 'is invalid')
  end
end
