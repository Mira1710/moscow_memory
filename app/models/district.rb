class District < ApplicationRecord
  belongs_to :administrative_area
  validates :name, presence: true, uniqueness: { scope: :administrative_area_id }
end
