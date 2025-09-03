class DropStocksTable < ActiveRecord::Migration[8.0]
  def change
    drop_table :stocks do |t|
      t.integer "product_id", null: false
      t.integer "quantity", null: false
      t.integer "reserved_quantity", default: 0, null: false
      t.json "available_colors"
      t.json "available_sizes"
      t.json "available_materials"
      t.datetime "created_at", null: false
      t.datetime "updated_at", null: false
      t.index ["product_id"], name: "index_stocks_on_product_id", unique: true
      t.index ["quantity"], name: "index_stocks_on_quantity"
      t.index ["reserved_quantity"], name: "index_stocks_on_reserved_quantity"
    end
  end
end
