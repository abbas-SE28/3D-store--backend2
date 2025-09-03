# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create admin users
admin_users = [
  {
    email_address: "admin@test.com",
    password: "admin123",
    password_confirmation: "admin123",
    first_name: "Super",
    last_name: "Admin",
    role: "admin"
  },
  {
    email_address: "abbas@admin.com",
    password: "abbas123",
    password_confirmation: "abbas123",
    first_name: "Abbas",
    last_name: "Admin",
    role: "admin"
  },
  {
    email_address: "dev@admin.com",
    password: "dev123456",
    password_confirmation: "dev123456",
    first_name: "Developer",
    last_name: "Admin",
    role: "admin"
  }
]

admin_users.each do |admin_data|
  user = User.find_or_create_by(email_address: admin_data[:email_address]) do |u|
    u.password = admin_data[:password]
    u.password_confirmation = admin_data[:password_confirmation]
    u.first_name = admin_data[:first_name]
    u.last_name = admin_data[:last_name]
    u.role = admin_data[:role]
  end
  
  if user.persisted?
    puts "✅ Admin user created/found: #{user.email_address}"
  else
    puts "❌ Failed to create admin user: #{admin_data[:email_address]} - #{user.errors.full_messages.join(', ')}"
  end
end

puts "\n🎉 Admin users seeded successfully!"
puts "\nYou can now login with:"
puts "📧 admin@test.com / admin123"
puts "📧 abbas@admin.com / abbas123"
puts "📧 dev@admin.com / dev123456"
