# Users

user1 = User.create!(
  email:    'lisa@email.com',
  password: 'password',
  admin: false

)

user2 = User.create!(
  email:    'homer@email.com',
  password: 'password',
  admin: false
)

user3=User.create!(
  email: 'admin@email.com',
  password: 'password',
  admin: true
)
#Dragons
dragon1 = Dragon.create!(
  name: "Aurora",
  size: "small",
  speed: 100,
  ability: "rewind",
  price: 1000.0,
  on_sale: true
)

dragon2 = Dragon.create!(
  name: "Blaze",
  size: "large",
  speed: 50,
  ability: "fast-forward",
  price: 2000.0,
  on_sale: false
)
dragon3 = Dragon.create!(
  name: "Shadow",
  size: "medium",
  speed: 70,
  ability: "rewind",
  price: 1500.0,
  on_sale: false
)
dragon4 = Dragon.create!(
  name: "Storm",
  size: "large",
  speed: 120,
  ability: "thunder",
  price: 3000.0,
  on_sale: false
)

address_1 = Address.create!(
  street_address: '3655 Southern Ave',
  city: 'MEM',
  state: 'TN',
  zipcode: '38111',
  user: user1
)

payment_1 = Payment.create!(
  card_type: 'Credit Card',
  card_number: '1234567890',
  expiry_date: Date.new(2024, 1, 31),
  user: user1
)

order1 = Order.create!(
  user: user1,
  address: address_1,
  payment: payment_1,
)

order_item_1 = OrderItem.create!(
  order: order1,
  dragon: dragon2,
  quantity: 3
)