class CreateGeocodingResults < ActiveRecord::Migration[8.1]
  def change
    create_table :geocoding_results do |t|
      t.references :address, null: false, foreign_key: true
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.string :formatted_address
      t.string :country
      t.string :state
      t.integer :status, default: 0

      t.timestamps
    end
  end
end
