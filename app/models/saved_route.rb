class SavedRoute < ApplicationRecord
  belongs_to :user
  validates :route_key, presence: true, uniqueness: { scope: :user_id }
  validate :known_route

  def self.catalogue
    Article.where(kind: "walking_route").index_by(&:legacy_route_key)
  end

  def card
    self.class.catalogue[route_key]
  end

  private

  def known_route
    errors.add(:route_key, "маршрут не найден") unless card
  end
end
