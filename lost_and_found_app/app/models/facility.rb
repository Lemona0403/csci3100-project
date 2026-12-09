class Facility < ApplicationRecord
  has_many :users, dependent: :restrict_with_error
  has_many :items, dependent: :restrict_with_error
  has_many :claims, dependent: :restrict_with_error
  
  validates :name, presence: true, uniqueness: true
  validates :location, presence: true
end
