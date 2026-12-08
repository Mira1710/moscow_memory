class MiniAppObservation < ApplicationRecord
  belongs_to :mini_app_journal
  mount_uploader :photo, MiniAppPhotoUploader
  validates :body, presence: true, length: { maximum: 5000 }
  validates :stop_key, inclusion: { in: MiniAppRoute::STOPS.map { |stop| stop[:key] } }
  validate :photo_size

  private

  def photo_size
    errors.add(:photo, "— максимум 20 МБ") if photo.present? && photo.size > 20.megabytes
  end
end
