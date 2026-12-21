class ContentSection < ApplicationRecord
  belongs_to :parent, class_name: "ContentSection", optional: true
  has_many :children, -> { order(:position, :id) }, class_name: "ContentSection", foreign_key: :parent_id, dependent: :destroy
  has_many :content_cards, -> { order(:position, :id) }, foreign_key: :section_id, dependent: :destroy
  validates :key, :kind, presence: true
  validates :key, uniqueness: true

  def intro_card
    content_cards.find(&:intro?)
  end

  def cards
    content_cards.reject(&:intro?)
  end
end
