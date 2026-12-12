# Khetiharii 🌾

A farmer-first crop marketplace built with Flutter and Firebase.

Khetiharii is designed to help farmers publish crop availability and connect directly with buyers. The current implementation includes email/password authentication, farmer/buyer account roles, crop listing creation and discovery, buyer order requests, and a farmer order inbox.

## Current marketplace scope

| Capability | Implementation |
|---|---|
| Email/password registration and sign-in | Firebase Authentication |
| Farmer and buyer roles | Firestore user profiles |
| Publish crop listings | Firestore `crop_listings` |
| Search active crops | Firestore prefix search |
| Request to buy available quantity | Firestore transaction |
| Buyer order history | Firestore query |
| Farmer request inbox | Firestore query |
| Accept, decline and complete orders | Role-checked Firestore updates |
| Data access control | `firestore.rules` |

## Stack

- Flutter / Dart
- Firebase Authentication
- Cloud Firestore
- Provider (legacy cart demo remains during migration)

## Firebase setup

The Android Firebase configuration is already present in `android/google-services.json`. Its Android package identifier must match `com.example.khetiharii` (the Gradle namespace/application ID in this repository).

1. Install Flutter and Firebase CLI.
2. Install dependencies: `flutter pub get`.
3. Enable **Email/Password** in Firebase Authentication.
4. Create a Cloud Firestore database.
5. Deploy rules and indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
6. Run on Android: `flutter run`.

The checked-in Firebase configuration only covers Android. Before running on iOS, web, macOS, Windows or Linux, configure each platform using FlutterFire CLI and provide its generated platform options. Do not assume Android configuration automatically configures other targets.

## Data model

### `users/{uid}`
- `uid`, `name`, `email`, `role` (`farmer` or `buyer`), `createdAt`

### `crop_listings/{listingId}`
- `farmerId`, `farmerName`, `cropName`, `cropNameLower`, `variety`, `description`
- `quantity`, `unit`, `pricePerUnit`
- `village`, `district`, `state`, `createdAt`, `status`

### `marketplace_orders/{orderId}`
- `listingId`, `buyerId`, `farmerId`, `cropName`
- `quantity`, `unit`, `unitPrice`, `totalPrice`, `status`, `createdAt`

## Important production work still required

- Inventory reservation and order creation should be moved to a trusted callable Cloud Function. The current client transaction validates listing availability and creates a request, but intentionally does not decrement stock; client-side stock writes are not trusted.
- Add server-side validation, rate limiting, audit logging and abuse protection.
- Add phone verification and verified farmer/business profiles.
- Add crop images using Firebase Storage with strict upload rules.
- Add payment integration only after settlement, refunds, dispute handling and legal requirements are designed.
- Add pagination, offline behavior, localization and accessibility checks.
- Add emulator-based Firestore rules tests and CI.

## Quality checks

Before release, run:

```bash
dart format .
flutter pub get
flutter analyze
flutter test
```

## Security

Review `firestore.rules` against your actual business requirements before production deployment. Never ship service-account credentials in the mobile app.

## Equipment rental estimates

Sign in as a farmer, tap **Rent equipment**, choose a listing and select
the first and last rental dates. The estimate counts both dates at the
displayed rate. Select the same date twice for one day. The picker covers
today through one year ahead and accepts rentals of 1–30 calendar days.
Copy the owner’s contact to confirm availability and costs directly.
No reservation, inventory change, crop order or payment occurs.

Deploy the updated Firestore rules before rollout. In a development project,
use the Firebase console or Admin SDK to seed an `equipment_listings`
document with these fields (replace the illustrative phone number with a
business contact approved for publication to farmer accounts).

| Field | Example | Requirements |
|---|---|---|
| name | Tractor | Nonblank string |
| village | Rampur | Nonblank string |
| status | active | Only active documents are readable |
| dailyRupees | 900 | Integer from 1 to 1,000,000 |
| contact | +919000000000 | String with +91 and ten digits starting with 6–9 |

Keep private data outside these documents. Farmers can read every field
of active documents. Malformed records are skipped by the app.
Client writes are disabled. Set status to inactive to withdraw a listing.

Run `dart tool/check_rentals.dart` for offline model checks and
`flutter test` for the full suite. In the Firestore emulator, verify that
a farmer can query active equipment, while an unrestricted query, inactive
document reads, buyer and anonymous reads, and all client writes fail.
Check that a three-day selection at ₹900/day shows ₹2700, cancelling does
nothing, and selecting 31 days shows a validation message.
