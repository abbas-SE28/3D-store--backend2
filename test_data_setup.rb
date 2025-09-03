#!/usr/bin/env ruby
# Test data setup script

require_relative 'config/environment'

puts "🚀 Setting up test data..."

# Create categories
categories = [
  { name: "Electronics", description: "Electronic devices and gadgets", is_active: true },
  { name: "Clothing", description: "Apparel and fashion items", is_active: true },
  { name: "Books", description: "Books and publications", is_active: true }
]

categories.each do |cat_data|
  category = Category.find_or_create_by(name: cat_data[:name]) do |c|
    c.description = cat_data[:description]
    c.is_active = cat_data[:is_active]
  end
  puts "✅ Category: #{category.name}"
end

# Create products
products = [
  {
    category: Category.find_by(name: "Electronics"),
    name: "iPhone 15",
    description: "Latest iPhone model",
    price: 999.99,
    sku: "IPHONE-15",
    is_active: true,
    product_type: "standard",
    is_featured: true
  },
  {
    category: Category.find_by(name: "Electronics"),
    name: "MacBook Pro",
    description: "Professional laptop",
    price: 2499.99,
    sku: "MBP-16",
    is_active: true,
    product_type: "standard",
    is_featured: false
  },
  {
    category: Category.find_by(name: "Clothing"),
    name: "Designer T-Shirt",
    description: "Premium cotton t-shirt",
    price: 49.99,
    sku: "TSHIRT-001",
    is_active: true,
    product_type: "standard",
    is_featured: false
  }
]

products.each do |prod_data|
  product = Product.find_or_create_by(sku: prod_data[:sku]) do |p|
    p.category = prod_data[:category]
    p.name = prod_data[:name]
    p.description = prod_data[:description]
    p.price = prod_data[:price]
    p.is_active = prod_data[:is_active]
    p.product_type = prod_data[:product_type]
    p.is_featured = prod_data[:is_featured]
  end
  
  # Create stock for each product
  unless product.stock
    Stock.create!(
      product: product,
      quantity: 100,
      reserved_quantity: 0
    )
  end
  
  puts "✅ Product: #{product.name} (SKU: #{product.sku})"
end

puts "\n🎉 Test data setup complete!"
puts "📊 Categories: #{Category.count}"
puts "📦 Products: #{Product.count}"
