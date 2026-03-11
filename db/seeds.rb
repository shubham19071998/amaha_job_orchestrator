# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
puts "Seeding clients..."

clients = [
  { name: "nike", concurrency_limit: 2 },
  { name: "adidas", concurrency_limit: 3 },
  { name: "puma", concurrency_limit: 1 }
]

clients.each do |client|
  Client.find_or_create_by!(name: client[:name]) do |c|
    c.concurrency_limit = client[:concurrency_limit]
  end
end

puts "Clients created successfully."