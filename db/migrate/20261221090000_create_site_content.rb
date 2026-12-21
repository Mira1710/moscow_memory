class CreateSiteContent < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description
      t.string :kind, null: false, default: "material"
      t.string :header_label
      t.string :hero_asset
      t.string :detail_key
      t.string :detail_hero_asset
      t.string :legacy_route_key
      t.string :photo_layout
      t.timestamps
    end
    add_index :articles, :slug, unique: true
    add_index :articles, :detail_key, unique: true
    add_index :articles, :legacy_route_key, unique: true

    create_table :content_sections do |t|
      t.string :key, null: false
      t.string :title
      t.text :description
      t.text :intro
      t.string :kind, null: false
      t.integer :position, null: false, default: 0
      t.references :parent, foreign_key: { to_table: :content_sections }
      t.timestamps
    end
    add_index :content_sections, :key, unique: true

    create_table :content_cards do |t|
      t.string :seed_key, null: false
      t.references :section, null: false, foreign_key: { to_table: :content_sections }
      t.references :article, null: false, foreign_key: true
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description
      t.string :image_asset
      t.integer :position, null: false, default: 0
      t.boolean :intro, null: false, default: false
      t.boolean :featured, null: false, default: false
      t.boolean :wide_photo, null: false, default: false
      t.timestamps
    end
    add_index :content_cards, :seed_key, unique: true
    add_index :content_cards, [ :section_id, :position ]

    create_table :article_periods do |t|
      t.string :seed_key, null: false
      t.references :article, null: false, foreign_key: true
      t.string :title
      t.string :date_label
      t.text :description
      t.string :image_asset
      t.string :caption
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :article_periods, :seed_key, unique: true

    create_table :route_stops do |t|
      t.string :seed_key, null: false
      t.references :article, null: false, foreign_key: true
      t.string :title
      t.string :address
      t.decimal :latitude
      t.decimal :longitude
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :route_stops, :seed_key, unique: true

    create_table :content_blocks do |t|
      t.string :seed_key, null: false
      t.references :article, null: false, foreign_key: true
      t.references :article_period, foreign_key: true
      t.references :route_stop, foreign_key: true
      t.references :parent, foreign_key: { to_table: :content_blocks }
      t.string :region, null: false
      t.string :kind, null: false
      t.string :title
      t.text :text
      t.string :label
      t.string :image_asset
      t.string :caption
      t.boolean :half_width, null: false, default: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :content_blocks, :seed_key, unique: true
    add_index :content_blocks, [ :article_id, :region, :position ]

    create_table :map_comparisons do |t|
      t.string :key, null: false
      t.string :before_asset, null: false
      t.string :after_asset, null: false
      t.string :before_label
      t.string :after_label
      t.timestamps
    end
    add_index :map_comparisons, :key, unique: true

    create_table :administrative_areas do |t|
      t.string :code, null: false
      t.string :title, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :administrative_areas, :code, unique: true

    create_table :districts do |t|
      t.references :administrative_area, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :districts, [ :administrative_area_id, :name ], unique: true

    add_reference :places, :article, foreign_key: true
    add_column :places, :image_asset, :string
    add_column :places, :map_slug, :string
    add_column :places, :map_position, :integer
    add_column :places, :map_visible, :boolean, null: false, default: true
    add_column :places, :lost, :boolean, null: false, default: false
    add_index :places, :map_slug, unique: true
  end
end
