class CreatePhotoStorages < ActiveRecord::Migration[8.0]
  def change
    create_table :photo_storages do |t|
      t.references :photo, null: false, foreign_key: true
      t.integer :provider, null: false, default: 0
      t.string :external_id, null: false
      t.string :bucket_type
      t.string :bucket_id
      t.integer :status, null: false, default: 0
      t.jsonb :metadata, null: false, default: {}
      t.datetime :last_synced_at

      t.timestamps
    end

    add_index :photo_storages, :metadata, using: :gin
    add_index :photo_storages, %i[provider external_id], unique: true
  end
end
