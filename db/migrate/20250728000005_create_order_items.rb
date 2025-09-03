class CreateOrderItems < ActiveRecord::Migration[8.0]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: true, foreign_key: true
      t.references :custom_product_request, null: true
      t.string :item_type, null: false
      t.string :product_name, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 12, scale: 2, null: false
      t.decimal :total_price, precision: 12, scale: 2, null: false
      t.string :selected_color
      t.string :selected_size
      t.string :selected_material
      t.timestamps

      t.index :item_type
      t.check_constraint 'quantity > 0', name: 'quantity_must_be_positive'
    end
  end
end 