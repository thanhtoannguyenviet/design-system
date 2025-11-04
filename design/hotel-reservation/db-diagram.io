// Use DBML to define your database structure
// Docs: https://dbml.dbdiagram.io/docs



Table users {
  user_id uuid [primary key]
  username varchar
  password varchar
  user_type varchar
  name varchar
  email varchar
  created_at timestamp
}

Table notifications {
  notification_id uuid [primary key]
  user_id uuid
  reservation_id uuid
  message varchar
  is_read boolean
  created_at timestamp
}

Table hotel_amenities {
  amenity_id uuid
  hotel_id uuid
}

Table amenities {
  amenity_id uuid
  name varchar
  description varchar
}

Table hotels {
  hotel_id uuid
  manager_id uuid
  name varchar
  description varchar
  address varchar
  created_at timestamp
}

Table reservations {
  reservation_id uuid
  user_id uuid
  hotel_id uuid
  room_type_id uuid
  check_in_date date
  check_out_date date
  total_price decimal
  status varchar
  created_at timestamp
}

Table room_types{
  room_type_id uuid
  hotel_id uuid
  name varchar
  description varchar
  bed_type varchar
  num_beds integer
  base_price decimal
  max_occupancy integer
}
Table rooms {
  room_id uuid
  room_type_id uuid
  room_number varchar 
}

Table room_type_amenities {
  amenity_id uuid
  room_type_id uuid
}

Table room_inventory {
  room_type_id uuid
  date date
  available_rooms integer
  created_at timestamp
}

Table room_pricing {
  room_type_id uuid
  date date
  price decimal
  created_at timestamp
}
Ref user_notifications: users.user_id < notifications.user_id

Ref user_hotels: users.user_id < hotels.manager_id

Ref user_reservations: users.user_id < reservations.user_id

Ref reservation_notifications: reservations.reservation_id < notifications.reservation_id

Ref hotel_room_types: hotels.hotel_id < room_types.hotel_id

Ref hotel_reservations: hotels.hotel_id < reservations.hotel_id

Ref hotel_amenities: hotels.hotel_id < hotel_amenities.hotel_id

Ref amenities_hotels: amenities.amenity_id < hotel_amenities.amenity_id

Ref amenities_room_types: amenities.amenity_id < room_type_amenities.amenity_id

Ref room_type_amenities: room_types.room_type_id < room_type_amenities.room_type_id

Ref room_type_reservations: room_types.room_type_id < reservations.room_type_id

Ref room_type_rooms: room_types.room_type_id < rooms.room_type_id

Ref room_type_room_pricing: room_types.room_type_id < room_pricing.room_type_id

Ref: room_types.room_type_id < room_inventory.room_type_id
