class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :sku, null: false
      t.boolean :is_active, default: true, null: false
      t.string :product_type, null: false
      t.json :images, default: []
      t.boolean :is_featured, default: false, null: false
      t.timestamps
    end

    add_index :products, :sku, unique: true
    add_index :products, :is_active
    add_index :products, :is_featured
    add_index :products, :product_type
  end
end 