class CreateStockMovements < ActiveRecord::Migration[8.0]
  def change
    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :movement_type
      t.integer :quantity
      t.integer :previous_stock
      t.integer :new_stock

      t.timestamps
    end
  end
end
