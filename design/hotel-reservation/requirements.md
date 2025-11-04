# Hotel Booking System 

## 1. Overview

A web-based platform for discovering hotels, searching available rooms, creating and managing reservations, and receiving notifications for key events.

## 2. Scope

- Search for hotels and room types with filters.
- Real-time availability and pricing checks during booking.
- Create, view, and cancel reservations.
- Basic notifications for key lifecycle events.
- Hotel and room management for operators.

Out of scope for v1: payments, loyalty programs, reviews, multi-currency, OTA integrations.

## 3. Definitions

- Hotel: A property containing one or more room types.
- Room Type: A categorized room offering with shared attributes and inventory (e.g., “Deluxe King”).
- Inventory: Count of available rooms per room type per date.
- Reservation: A booking for a user covering a date range for a room type.

## 4. User Roles

- Guest User: Browses and searches.
- Registered User: Books, cancels, views history, manages default booking info.
- Operator/Admin: Manages hotels, room types, pricing, inventory.

## 5. Functional Requirements

### 5.1 Hotel Management (Operator/Admin)

- Create, update, deactivate hotels.
- Create, update, delete room types per hotel.
- Set and update base price per room type.
- Manage inventory per room type per date.
- View inventory and booking utilization.

### 5.2 Search and Discovery (All)

- Search by:
    - Location
    - Check-in date and check-out date
    - Guests count
    - Number of beds
    - Price range
- Results should display matching hotels and room types with:
    - Name, images, location
    - Room type attributes
    - Price for selected dates
    - Availability status

### 5.3 Reservation (Registered User)

- Create reservation:
    - Select hotel, room type, date range, guests.
    - Availability re-check at confirmation.
    - Lock inventory during confirmation window.
    - Persist reservation with unique ID and status “Confirmed”.
- Cancel reservation:
    - Allowed up to defined policy time.
    - Inventory is returned upon cancellation.
- Default information:
    - Users can save default guest details and contact info to reuse in future reservations.

### 5.4 Reservation History (Registered User)

- List past and upcoming reservations.
- View reservation details:
    - Hotel, room type, dates, guests, price paid, status, creation time, cancellation time.

### 5.5 Notifications (Registered User)

- Send notifications for:
    - Reservation confirmed
    - Reservation cancelled
    - Inventory or price change impacting a pending action (optional)
- Channels:
    - Email (v1)
    - In-app notifications (v1)
    - SMS (future)

## 6. Non-Functional Requirements

### 6.1 Performance and Latency

- P95 search response: ≤ 500 ms with cached catalog.
- P95 reservation confirmation: ≤ 800 ms including availability check and inventory lock.
- Pagination for search results.

### 6.2 Consistency

- Strong consistency for inventory operations:
    - Prevent overselling with atomic decrement on confirmation.
    - Idempotent reservation creation with client-provided idempotency key.
- Eventual consistency acceptable for read models and caches.

### 6.3 Availability and Reliability

- Target 99.9% uptime for core APIs.
- Graceful degradation of non-critical features (e.g., images).
- Retry policies with backoff for notification delivery.

### 6.4 Security and Compliance

- Authentication required for reservation creation and history.
- Encrypt PII at rest and in transit.
- Role-based access control for admin endpoints.
- Audit log for inventory and price changes.

### 6.5 Scalability

- Horizontal scaling for search and read-heavy workloads via caching and denormalized views.
- Sharded or partitioned inventory by hotel and date.

### 6.6 Observability

- Structured logs with correlation IDs.
- Metrics:
    - Search latency, conversion rate
    - Reservation success/failure rates
    - Inventory adjustment errors
- Alerts on elevated error rates and inventory lock contention.

## 7. Data Model (Logical)

- Hotel
    - id, name, location, description, status
- RoomType
    - id, hotelId, name, bedCount, capacity, amenities[], basePrice, status
- Inventory
    - roomTypeId, date, availableCount
- PriceOverride (optional)
    - roomTypeId, dateRange, price
- Reservation
    - id, userId, hotelId, roomTypeId, checkIn, checkOut, guests, totalPrice, status, createdAt, cancelledAt
- UserDefaultInfo
    - userId, fullName, phone, email, preferences (optional)
- Notification
    - id, userId, type, payload, status, createdAt, deliveredAt

## 8. API Outline (v1, REST)

- GET /search?location=&checkIn=&checkOut=&guests=&beds=&minPrice=&maxPrice
- POST /reservations
    - Headers: Idempotency-Key
    - Body: hotelId, roomTypeId, checkIn, checkOut, guests, contactInfo
- GET /reservations/{id}
- GET /reservations?mine=true
- POST /reservations/{id}/cancel
- Admin
    - POST/PUT /admin/hotels
    - POST/PUT/DELETE /admin/room-types
    - PUT /admin/inventory
    - PUT /admin/prices

## 9. Business Rules

- Check-out date must be after check-in date.
- Guests must not exceed room type capacity.
- Price calculation:
    - Sum of nightly price per date, using override if present else base price.
- Cancellation policy:
    - Free cancellation up to policy-defined hours before check-in.
- Inventory:
    - Atomic decrement on confirmation.
    - Restore on cancellation.
- Reservation states: Pending, Confirmed, Cancelled.

## 10. Flows

### 10.1 Reservation Creation

1. User selects hotel, room type, dates.
2. System calculates price and soft-checks availability.
3. User confirms; system locks inventory and re-validates.
4. On success: persist reservation, decrement inventory, emit event, send notifications.

### 10.2 Cancellation

1. User requests cancel.
2. Validate policy and state.
3. Set status Cancelled, restore inventory, emit event, send notifications.

## 11. Error Handling

- 400: validation errors.
- 401/403: authentication/authorization failures.
- 404: resources not found.
- 409: inventory conflict or idempotency conflict.
- 422: business rule violations.
- 5xx: transient or server errors with retriable guidance where applicable.

## 12. Future Enhancements

- Payments and refunds
- Promotions and coupons
- Multi-currency and localization
- Reviews and ratings
- Partner/OTA integrations
- Waitlists and overbooking strategies