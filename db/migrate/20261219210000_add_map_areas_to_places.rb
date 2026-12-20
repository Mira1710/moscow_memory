class AddMapAreasToPlaces < ActiveRecord::Migration[8.1]
  def change
    add_column :places, :administrative_area, :string
    add_column :places, :district, :string
  end
end
