class Article < ApplicationRecord
  has_many :content_cards, dependent: :destroy
  has_many :content_blocks, -> { order(:position, :id) }, dependent: :destroy
  has_many :article_periods, -> { order(:position, :id) }, dependent: :destroy
  has_many :route_stops, -> { order(:position, :id) }, dependent: :destroy
  has_many :places, dependent: :nullify
  validates :slug, :title, :kind, presence: true
  validates :slug, uniqueness: true

  def blocks_in(region)
    content_blocks.where(region: region, parent_id: nil, article_period_id: nil, route_stop_id: nil)
  end
end
