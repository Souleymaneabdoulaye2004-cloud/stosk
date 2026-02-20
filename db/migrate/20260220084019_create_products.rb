class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.float :price
      t.integer :minimum_stock
      t.integer :current_stock
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :products, :name, unique: true
  end
end
