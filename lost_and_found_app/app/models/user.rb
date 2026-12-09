class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable, :lockable

  before_destroy :release_pending_claim_items

  belongs_to :facility, optional: true
  has_many :claims, dependent: :destroy
  has_many :items, through: :claims

  enum :role, {general: 0, staff: 1, admin: 2}, default: :general
  #ensure staff have facility_id, general users have no facility_id
  validates :name, presence: true
  validates :name, length: { maximum: 50 }
  validates :name, uniqueness: { case_sensitive: true }, on: :create
  validates :facility_id, presence: true, if: :staff?
  validates :facility_id, absence: true, if: -> { general? || admin? }
  validate :password_has_three_character_types, if: -> { password.present? }
  validate :only_one_admin, if: :admin?

  def unauthenticated_message
    message = super
    return message unless message == :locked && locked_at

    remaining_seconds = (self.class.unlock_in - (Time.current - locked_at)).ceil
    return message unless remaining_seconds.positive?

    minutes, seconds = remaining_seconds.divmod(60)
    I18n.t("devise.failure.locked_with_time", minutes:, seconds:)
  end

  private

  def release_pending_claim_items
    claims.pending.includes(:item).each do |claim|
      item = claim.item
      next unless item.claim_pending?
      next if item.claims.pending.where.not(id: claim.id).exists?

      item.cancel_claim!
    end
  end

  def password_has_three_character_types
    character_types = [
      password.match?(/[A-Z]/),
      password.match?(/[a-z]/),
      password.match?(/[0-9]/),
      password.match?(/[^A-Za-z0-9\s]/)
    ]

    return if character_types.count(true) >= 3

    errors.add(:password, "must include at least three of uppercase letters, lowercase letters, numbers, and symbols")
  end

  def only_one_admin
    return unless User.admin.where.not(id: id).exists?
    errors.add(:role, "there should not be more than one admin.")
  end
end
