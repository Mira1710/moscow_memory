class ContentBlock < ApplicationRecord
  belongs_to :article
  belongs_to :article_period, optional: true
  belongs_to :route_stop, optional: true
  belongs_to :parent, class_name: "ContentBlock", optional: true
  has_many :children, -> { order(:position, :id) }, class_name: "ContentBlock", foreign_key: :parent_id, dependent: :destroy
  validates :seed_key, :region, :kind, presence: true
  validates :seed_key, uniqueness: true
end
