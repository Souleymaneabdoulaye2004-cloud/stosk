admin = User.create!(email: "admin@gmail.com", phone: "90000000", password: "password", password_confirmation: "password", role: :admin, username: "Admin")

puts "Admin user created with email: #{admin.email}"

User.create!(
  email: "users@gmail.com",
  password: "password",
  password_confirmation: "password",
  username: "SimpleUser",
  role: :user,
  phone: "90000001"
)

puts "Seed terminé : Utilisateurs créés ou déjà présents !"