class Announcement < ApplicationRecord
  MAX_COUNT = 3

  scope :published, -> { order(created_at: :desc, id: :desc) }

  validates :content, presence: true
  validate :within_announcement_limit, on: :create

  private

  def within_announcement_limit
    return if self.class.count < MAX_COUNT

    errors.add(:base, "A maximum of #{MAX_COUNT} announcements can be active.")
  end
end
