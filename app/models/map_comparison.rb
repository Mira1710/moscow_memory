class MapComparison < ApplicationRecord
  validates :key, :before_asset, :after_asset, presence: true
  validates :key, uniqueness: true
end
