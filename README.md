# SIRRAH — Curated 1-of-1 Archive Storefront

**Live Store:** [https://sirrah.pk](https://sirrah.pk)

A full-stack, responsive **Flutter Web & Android** e-commerce platform built for curated 1-of-1 winter archive apparel, featuring real-time inventory locking, an editorial shoppable lookbook (**The Styling Journal**), and Cash on Delivery (COD) checkout.

---

## Key Engineering Highlights

* **Adaptive Responsive UI (`LayoutBuilder`):** Seamless switching between a 4-column desktop flagship layout (`DesktopHomeScreen`) and a touch-first 2-column mobile experience (`MobileHomeScreen` / Android APK).
* **Atomic 1-of-1 Inventory Locking (`runTransaction`):** Prevents double-purchase race conditions on unique 1-of-1 items during concurrent checkouts and updates live `SOLD OUT` states across all connected clients via Firestore `Stream`s.
* **Image & Scroll Optimization:** Dynamic Cloudinary URL transformations (`w_650,q_auto,f_auto`) shrink raw studio assets to ~50 KB WebP/AVIF payloads for fast mobile and desktop browsing.
* **The Styling Journal (Shop the Look):** Editorial multi-piece lookbook spreads dynamically linked to live Firestore product availability and measurements.
* **Production Deployment & Security:** Deployed on **Firebase Hosting** behind **Cloudflare DNS** (`sirrah.pk`), backed by least-privilege **Firestore Security Rules**, non-blocking order webhook alerts (`http`), and automated unit/widget tests.

---

## Architecture & Tech Stack

* **Framework:** Flutter (Web & Android) • Dart
* **State Management:** Riverpod (`NotifierProvider`, `StreamProvider`)
* **Backend & Hosting:** Cloud Firestore (Repository Pattern), Firebase Hosting, Cloudflare DNS
* **Media CDN:** Cloudinary
* **Testing:** `flutter_test` (Unit tests for model parsing, bag 1-of-1 rules, delivery math & widget zero-overflow checks)

```text
lib/
├── config/          # Brand constants, social links & Cloudinary URL optimizer
├── data/            # Curated Journal lookbook definitions
├── models/          # Null-safe ProductModel & MeasurementModel serialization
├── providers/       # Riverpod streams, Bag/Wishlist state & atomic COD checkout
├── repositories/    # Abstract ProductRepository & Firestore implementation
├── screens/         # Desktop, Mobile & ProductDetails responsive views
├── theme/           # Monochrome luxury theme
└── widgets/         # Headers, catalogs, Journal spreads, Concierge & Footer