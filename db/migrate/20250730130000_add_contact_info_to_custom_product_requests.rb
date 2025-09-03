class AddContactInfoToCustomProductRequests < ActiveRecord::Migration[7.1]
  def change
    add_reference :custom_product_requests, :user, null: true, foreign_key: true
    add_column :custom_product_requests, :contact_email, :string
    add_column :custom_product_requests, :contact_phone, :string
  end
end 