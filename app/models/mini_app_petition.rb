class MiniAppPetition < ApplicationRecord
  belongs_to :place, optional: true
  belongs_to :mini_app_journal, optional: true
  has_many :signatures, class_name: "MiniAppSignature", dependent: :destroy

  validates :title, :place_name, :address, :description, presence: true
  validates :title, :place_name, :address, length: { maximum: 200 }
  validates :description, length: { maximum: 5000 }
  validates :petition_url, length: { maximum: 1000 }
  validates :demo_supporters_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :petition_link

  def map_key
    return "petition-volkhonka" if seed_key == "site-doma-na-volkhonke"
    return place.article.slug if place&.article&.kind == "petition"

    "petition-#{id}"
  end

  private

  def petition_link
    return if petition_url.blank?

    uri = URI.parse(petition_url)
    unless uri.is_a?(URI::HTTPS) && uri.host.present? && uri.userinfo.nil?
      errors.add(:petition_url, "должна быть HTTPS-ссылкой")
    end
  rescue URI::InvalidURIError
    errors.add(:petition_url, "неверная ссылка")
  end
end
