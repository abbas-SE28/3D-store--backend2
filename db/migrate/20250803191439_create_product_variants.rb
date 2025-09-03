class CreateProductVariants < ActiveRecord::Migration[8.0]
  def change
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :sku, null: false
      t.string :color
      t.string :size
      t.string :material
      t.integer :quantity, null: false, default: 0
      t.decimal :price_adjustment, precision: 10, scale: 2, default: 0

      t.timestamps
    end

    add_index :product_variants, :sku, unique: true
    add_index :product_variants, [:product_id, :color, :size, :material], 
              unique: true, name: 'index_variants_on_product_and_attributes'
    add_index :product_variants, :quantity
  end
end
