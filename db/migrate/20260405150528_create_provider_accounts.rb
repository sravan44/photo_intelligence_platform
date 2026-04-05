class CreateProviderAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :provider_accounts do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :provider, null: false, default: 0
      t.text :access_token_ciphertext
      t.text :refresh_token_ciphertext
      t.datetime :expires_at
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :provider_accounts, %i[user_id provider], unique: true
    add_index :provider_accounts, :metadata, using: :gin
  end
end
