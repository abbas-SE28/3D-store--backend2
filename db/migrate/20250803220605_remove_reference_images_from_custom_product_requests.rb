class RemoveReferenceImagesFromCustomProductRequests < ActiveRecord::Migration[8.0]
  def change
    remove_column :custom_product_requests, :reference_images, :string
  end
end
