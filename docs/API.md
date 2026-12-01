# SecondStitch REST API Documentation

Base URL: `http://localhost:5000/api`

All responses return JSON with `{ "success": true, "data": ... }` or `{ "success": false, "error": { "code": "...", "message": "..." } }`.

## Authentication (`/api/auth`)

| Method | Endpoint | Auth | Description |
| :--- | :--- | :--- | :--- |
| `POST` | `/auth/register` | Public | Create customer account, returns `user`, `accessToken`, `refreshToken` |
| `POST` | `/auth/login` | Public | Authenticate user, returns JWT access + refresh tokens |
| `POST` | `/auth/refresh` | Public | Rotate refresh token and issue new access token |
| `POST` | `/auth/logout` | Bearer | Revoke refresh token |
| `POST` | `/auth/forgot-password` | Public | Issue 6-digit password reset OTP (`devOtpPreview` returned only outside production) |
| `POST` | `/auth/verify-otp` | Public | Verify 6-digit OTP |
| `POST` | `/auth/reset-password` | Public | Reset password with verified OTP and revoke active refresh tokens |

## Users & Addresses (`/api/users`, `/api/addresses`)

| Method | Endpoint | Auth | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/users/me` | Bearer | Current user profile |
| `PUT` | `/users/me` | Bearer | Update `fullName`, `phone`, `avatarUrl` |
| `POST` | `/users/me/avatar` | Bearer | Multipart upload (`avatar` field, JPEG/PNG/WebP max 5MB) |
| `PUT` | `/users/me/password` | Bearer | Change password |
| `POST` | `/users/me/fcm-token` | Bearer | Register device FCM token |
| `GET` | `/addresses` | Bearer | List user saved addresses |
| `POST` | `/addresses` | Bearer | Create address |
| `PUT` | `/addresses/:id` | Bearer | Update address |
| `PATCH` | `/addresses/:id/default` | Bearer | Set default address |
| `DELETE` | `/addresses/:id` | Bearer | Delete address |

## Repair Services & Repair Orders (`/api/services`, `/api/repairs`)

| Method | Endpoint | Auth | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/services` | Public | List/search repair services (`q`, `category`, `garmentType`, `featured`, `page`, `limit`) |
| `GET` | `/services/:id` | Public | Service details by ID or slug |
| `POST` | `/repairs/upload` | Bearer | Upload up to 5 garment photos (`photos` field) |
| `GET` | `/repairs` | Bearer | List authenticated user's repair orders (`status`, `page`, `limit`) |
| `GET` | `/repairs/:id` | Bearer | Single repair order with timeline |
| `POST` | `/repairs` | Bearer | Create repair booking (`serviceId`, `garmentCategory`, `garmentTitle`, `issueDescription`, `garmentPhotos`, `addressId`, `pickupDate`, `pickupTimeSlot`) |
| `PATCH` | `/repairs/:id/status` | Bearer | Tailor/admin advances status across 9 stages (`Pending` → `Completed`); customer may cancel before pickup |

## Rental Catalog & Bookings (`/api/rentals`, `/api/bookings`)

| Method | Endpoint | Auth | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/rentals` | Public | Search/filter rentals (`q`, `category`, `occasion`, `size`, `sort`, `minPrice`, `maxPrice`, `page`, `limit`) |
| `GET` | `/rentals/:id` | Public | Product detail & reviews |
| `POST` | `/rentals/:id/availability` | Public | Validate date range (`startDate`, `endDate`, `size`) against active bookings and compute pricing |
| `GET` | `/bookings` | Bearer | User's rental bookings |
| `GET` | `/bookings/:id` | Bearer | Single rental booking detail |
| `POST` | `/bookings` | Bearer | Create rental booking (backend re-validates availability and blocks double-booking with `409 RENTAL_UNAVAILABLE`) |
| `PATCH` | `/bookings/:id/cancel` | Bearer | Cancel `Pending`/`Confirmed` booking |

## Wishlist, Reviews, Notifications & Support

| Method | Endpoint | Auth | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/wishlist` | Bearer | List saved rental items and repair services |
| `POST` | `/wishlist/toggle` | Bearer | Toggle rental or service saved state |
| `DELETE` | `/wishlist/:id` | Bearer | Remove saved item |
| `GET` | `/reviews` | Public | List reviews by `targetType` & `targetId` |
| `POST` | `/reviews` | Bearer | Submit rating (1–5) & comment |
| `GET` | `/notifications` | Bearer | List notifications & `unreadCount` |
| `PATCH` | `/notifications/:id/read` | Bearer | Mark single notification read |
| `PATCH` | `/notifications/read-all` | Bearer | Mark all notifications read |
| `GET` | `/support/faqs` | Public | Searchable FAQ list (`q`) |
| `GET` | `/support/requests` | Bearer | User's support tickets |
| `POST` | `/support/requests` | Bearer | Submit support / order assistance ticket |
