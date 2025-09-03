class CreateCartItems < ActiveRecord::Migration[8.0]
  def change
    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.string :selected_color
      t.string :selected_size
      t.string :selected_material
      t.timestamps
    end

    add_index :cart_items, [:cart_id, :product_id]
  end
end 