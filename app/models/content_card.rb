class ContentCard < ApplicationRecord
  belongs_to :section, class_name: "ContentSection"
  belongs_to :article
  validates :seed_key, :slug, :title, presence: true
  validates :seed_key, uniqueness: true
end
