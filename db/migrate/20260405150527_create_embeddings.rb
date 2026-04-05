class CreateEmbeddings < ActiveRecord::Migration[8.0]
  def change
    create_table :embeddings do |t|
      t.references :photo, null: false, foreign_key: true
      t.vector :vector, limit: 1536

      t.timestamps
    end
  end
end
