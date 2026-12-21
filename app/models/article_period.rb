class ArticlePeriod < ApplicationRecord
  belongs_to :article
  has_many :content_blocks, -> { order(:position, :id) }, dependent: :destroy
  validates :seed_key, presence: true, uniqueness: true
end
