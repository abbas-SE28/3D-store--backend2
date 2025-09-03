class CreateCustomProductRequests < ActiveRecord::Migration[8.0]
  def change
    create_table :custom_product_requests do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :estimated_price, precision: 12, scale: 2
      t.string :status, null: false, default: 'pending_review'
      t.json :specifications # For custom options like colors, materials, etc.
      t.json :reference_images # URLs to reference images
      t.text :admin_notes
      t.timestamps

      t.index :status
    end

    # Add custom_product_request_id to products table
    add_reference :products, :custom_product_request, null: true, foreign_key: true
  end
end 