class CreateStocks < ActiveRecord::Migration[8.0]
  def change
    create_table :stocks do |t|
      t.references :product, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.integer :quantity, null: false
      t.integer :reserved_quantity, null: false, default: 0
      t.json :available_colors
      t.json :available_sizes
      t.json :available_materials
      t.timestamps

      t.index :quantity
      t.index :reserved_quantity
    end
  end
end 