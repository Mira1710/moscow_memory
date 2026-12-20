class MiniAppJournal < ApplicationRecord
  belongs_to :user, optional: true
  has_many :petitions, class_name: "MiniAppPetition", dependent: :nullify
  has_many :signatures, class_name: "MiniAppSignature", dependent: :destroy
  has_many :observations, class_name: "MiniAppObservation", dependent: :destroy
  validates :mode, inclusion: { in: %w[online city] }
  validates :visitor_token, presence: true, uniqueness: true
end
