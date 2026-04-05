class CreatePhotos < ActiveRecord::Migration[8.0]
  def change
    create_table :photos do |t|
      t.string :file_name, null: false
      t.string :content_hash, null: false, comment: "SHA256 hex digest; logical 'hash' from spec"
      t.string :storage_url

      t.timestamps
    end

    add_index :photos, :content_hash, unique: true
  end
end
