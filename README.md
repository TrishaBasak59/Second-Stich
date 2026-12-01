# SecondStitch

> *"Give Your Clothes a Second Life."*

SecondStitch is a full-stack sustainable fashion mobile platform built with **Flutter (Material 3 + Riverpod + GoRouter + Dio)** and **Node.js / Express / TypeScript / MongoDB**, following the SecondStitch Figma design system (`#F7F4EF`, `#E8DFD3`, `#2B1915`, `#8F8982`, `#B7AA9A`, `#FFFFFF`, `#E9E2D9`, `#F1ECE5`).

---

## Repository Structure

```text
ST/
├── backend/                  # Node.js + Express + TypeScript + MongoDB REST API
│   ├── src/
│   │   ├── config/           # Env validation & Mongoose connection
│   │   ├── middleware/       # JWT auth, RBAC, Zod validation, centralized errors
│   │   ├── models/           # 10 Mongoose schemas
│   │   ├── modules/          # Feature-grouped REST routes (auth, users, repairs, rentals, etc.)
│   │   ├── routes/           # /api router mount
│   │   ├── services/         # Token, Storage (Cloudinary/local), FCM/In-App Notifications
│   │   ├── validators/       # Zod request schemas
│   │   └── utils/            # Seed script & asyncHandler
│   ├── tests/                # Vitest + Supertest integration suite
│   ├── uploads/              # Catalog imagery & local dev garment uploads
│   └── .env.example
├── mobile/                   # Flutter & Dart mobile application (feature-first)
│   ├── assets/images/        # Editorial fashion & catalog photography
│   ├── lib/
│   │   ├── app/              # App root, GoRouter, Material 3 theme, config
│   │   ├── core/             # Dio JWT client, SecureStorage, reusable UI components
│   │   ├── features/         # 13 feature modules (splash, onboarding, auth, home, explore, repair, rental, checkout, orders, wishlist, profile, notifications, support)
│   │   └── shared/models/    # Strongly typed Dart domain models
│   └── test/                 # Flutter unit & widget tests
└── docs/
    ├── API.md
    ├── SETUP_AND_ANDROID_BUILD.md
    └── TESTING_REPORT.md
```

---

## Quick Start

1. **Start MongoDB & Backend API**
   ```bash
   cd backend
   npm install
   cp .env.example .env   # configure MONGODB_URI and JWT secrets
   npm run seed
   npm run dev
   ```
   API runs at `http://localhost:5000`. Health check: `GET /health`.

2. **Run Flutter App**
   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```
   - Android emulator automatically connects to `http://10.0.2.2:5000/api`.
   - Override for a physical device via `--dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:5000`.

3. **Seeded Demo Accounts**
   - Customer: `ayesha@secondstitch.app` / `SecondStitch@2026`
   - Tailor: `tailor@secondstitch.app` / `SecondStitch@2026`

---

## External Integrations & Configuration Status

| Integration | Behavior When Configured | Behavior When Unconfigured |
| :--- | :--- | :--- |
| **Cloudinary** | Uploads garment & avatar photos to `secondstitch/*` folders. | Safely stores validated JPEG/PNG/WebP files locally under `backend/uploads/` and serves via `/uploads`. |
| **Firebase Cloud Messaging** | Dispatches push notifications to user `fcmTokens` via `firebase-admin`. | Saves all notifications in MongoDB and serves them in the in-app Notification Center (`GET /api/notifications`). |
| **Google Maps** | `GOOGLE_MAPS_API_KEY` ready for address geocoding/validation. | Addresses store Dhaka street/area/city and optional coordinates cleanly without a map tile key. |
| **Online Payment (bKash / SSLCommerz)** | Reserved in backend payment enum & checkout UI. | Bangladesh MVP uses **Cash on Pickup** / **Cash on Delivery**; online payment is transparently labeled *Coming soon*. |
