class SavedRoute < ApplicationRecord
  belongs_to :user
  validates :route_key, presence: true, uniqueness: { scope: :user_id }
  validate :known_route

  def self.catalogue
    catalogue = YAML.safe_load_file(Rails.root.join("config/walking_routes.yml"))
    cards = catalogue.fetch("sections").flat_map { |section| section.fetch("cards") }
    cards.index_by { |card| card.fetch("image") }
  end

  def card
    self.class.catalogue[route_key]
  end

  private

  def known_route
    errors.add(:route_key, "маршрут не найден") unless card
  end
end
