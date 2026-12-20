class ArticleComment < ApplicationRecord
  belongs_to :user

  validates :subject, presence: true, format: { with: /\A(?:place-\d+|petition-\d+|route-zamoskvorechye|petition-volkhonka)\z/ }
  validates :body, presence: true, length: { maximum: 5000 }
end
