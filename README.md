# E-Commerce (Flutter, Clean Architecture + Riverpod)

Cross‑platform e-commerce app scaffold that runs on **Android, iOS, Web, Windows, macOS, Linux** with:

- **State management**: Riverpod
- **Routing**: GoRouter (auth + role guards)
- **Auth**: Supabase Auth (Email/Password + Google), with **demo mode fallback**
- **Architecture**: clean, modular, feature-first (presentation/domain/data)
- **UI**: Material 3, responsive nav (rail on wide screens), light/dark mode

> If you don’t configure Supabase yet, the app runs in **Demo Mode** with dummy products and demo role sign-in.

## Project structure (high-level)

```
lib/
  main.dart
  src/
    app/
      app_router.dart
      theme/
        app_theme.dart
        theme_mode_controller.dart
    core/
      auth/
        app_role.dart
        app_user.dart
        session_providers.dart
    features/
      auth/presentation/sign_in_page.dart
      catalog/
        data/dummy_products.dart
        data/dummy_product_repository.dart
        domain/product.dart
        domain/product_repository.dart
        presentation/catalog_providers.dart
        presentation/product_list_page.dart
        presentation/product_details_page.dart
      cart/
        domain/cart_item.dart
        presentation/cart_controller.dart
        presentation/cart_page.dart
      wishlist/presentation/wishlist_controller.dart
      wishlist/presentation/wishlist_page.dart
      orders/
        domain/order.dart
        presentation/orders_controller.dart
        presentation/orders_page.dart
      payments/presentation/payment_sheet.dart
      profile/presentation/profile_page.dart
      dashboard/presentation/
        customer_shell.dart
        seller_dashboard_page.dart
        admin_dashboard_page.dart
docs/
  supabase_schema.sql
  api_sample.md
```

## Run (Demo Mode)

```bash
flutter pub get
flutter run
```

## Run with Supabase (Auth + roles)

1. Create a Supabase project.
2. Apply schema from `docs/supabase_schema.sql` (SQL editor).
3. Configure Google OAuth in Supabase (Authentication → Providers → Google).
4. Run with environment values:

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

### Roles

This scaffold reads role from `auth.users.user_metadata.role` (and writes it on sign-in/sign-up).
For production, store role in a `profiles` table and enforce with RLS policies (see `docs/supabase_schema.sql`).

## Build & deployment

- **Android APK**:

```bash
flutter build apk --release
```

- **iOS** (macOS required):

```bash
flutter build ios --release
```

- **Web**:

```bash
flutter build web --release
```

- **Windows**:

```bash
flutter build windows --release
```

- **macOS**:

```bash
flutter build macos --release
```

- **Linux**:

```bash
flutter build linux --release
```

## Backend API (sample)

See `docs/api_sample.md` for a REST-style API layout you can implement in Node.js (or mirror as Supabase Edge Functions).
