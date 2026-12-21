class AdministrativeArea < ApplicationRecord
  has_many :districts, -> { order(:position, :id) }, dependent: :destroy
  validates :code, :title, presence: true
  validates :code, uniqueness: true
end
