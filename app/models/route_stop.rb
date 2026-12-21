class RouteStop < ApplicationRecord
  belongs_to :article
  has_many :content_blocks, -> { order(:position, :id) }, dependent: :destroy
  validates :seed_key, presence: true, uniqueness: true
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_blank: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_blank: true
end
