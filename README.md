# 🏛️ Maison Couture House — Flutter App

A luxury fashion e-commerce app built from Figma designs.  
Screens: Splash → Onboarding → Login → Home → Categories → Products → Cart → Checkout → Payment → Profile → Wishlist → Track Order → Settings → Notifications

---

## 📁 Project Structure

```
lib/
├── main.dart                  ← App entry + all routes
├── theme/
│   └── app_theme.dart         ← Colors, TextStyles, Decorations
├── widgets/
│   └── shared_widgets.dart    ← Logo, AppBar, BottomNav, ProductCard, GoldButton…
└── screens/
    ├── splash_screen.dart
    ├── onboarding_screen.dart
    ├── auth_screens.dart       ← LoginScreen + SignUpScreen
    ├── home_page.dart
    ├── product_screens.dart    ← CategoryPage + ProductListingPage + ProductDetailsPage
    ├── cart_screens.dart       ← CartPage + CheckoutPage + PaymentPage
    └── other_screens.dart      ← WishlistPage + ProfilePage + NotificationsPage
                                   + SettingsPage + SearchPage + OrderTrackingPage
```

---

## 🚀 Setup Steps

### Step 1 — Copy files into Android Studio project

Replace the entire `lib/` folder and `pubspec.yaml` in your existing Flutter project with the files provided.

### Step 2 — Download fonts (required)

Download from Google Fonts and place in `assets/fonts/`:

**Cormorant Garamond:**
- https://fonts.google.com/specimen/Cormorant+Garamond
- Files needed: Regular (400), Medium (500), Light (300), SemiBold (600)

**Montserrat:**
- https://fonts.google.com/specimen/Montserrat
- Files needed: Light (300), Regular (400), Medium (500), SemiBold (600), Bold (700)

```
assets/
└── fonts/
    ├── CormorantGaramond-Regular.ttf
    ├── CormorantGaramond-Medium.ttf
    ├── CormorantGaramond-Light.ttf
    ├── CormorantGaramond-SemiBold.ttf
    ├── Montserrat-Light.ttf
    ├── Montserrat-Regular.ttf
    ├── Montserrat-Medium.ttf
    ├── Montserrat-SemiBold.ttf
    └── Montserrat-Bold.ttf
```

### Step 3 — Copy your images

Copy your Figma project images into `assets/images/`.  
The app references these image names:
```
home1.jpeg  home2.jpeg  home3.jpeg  home4.jpeg  home5.jpeg
home6.jpeg  home7.jpeg  home8.jpeg  home9.jpeg  home10.jpeg
home11.jpeg home12.jpeg home13.jpeg home14.jpeg home15.jpeg
home16.jpeg pl1.jpeg pl2.jpeg pl3.jpeg pl4.jpeg pl5.jpeg
pl6.jpeg pl7.jpeg pl8.webp w1.jpeg w2.jpeg w3.jpeg
s1.jpeg s2.jpeg s3.jpeg s4.jpeg s5.jpeg
onboarding1.jpeg onboarding2.jpeg onboarding3.jpeg c1.jpeg
```

> ✅ **Images are optional** — the app gracefully falls back to colored containers if images are missing.

### Step 4 — Create asset folders

```bash
mkdir -p assets/images
mkdir -p assets/fonts
```

### Step 5 — Run flutter pub get

```bash
flutter pub get
```

### Step 6 — Run the app

```bash
flutter run
```

---

## 🎨 Design System (matches Figma)

| Token | Value |
|---|---|
| Gold | `#D4AF37` |
| Gold Light | `#F4E4C1` |
| Dark | `#1A1A1A` |
| Grey | `#6B6B6B` |
| Cream/Background | `#F5F1E8` |
| Border | `#E8E3D8` |
| Display Font | Cormorant Garamond |
| Body Font | Montserrat |

---

## 🗺️ Navigation Map

```
/                  → SplashScreen       (auto → /onboarding after 3s)
/onboarding        → OnboardingScreen   (3 slides, NEXT → /login)
/login             → LoginScreen        (→ /home, /signup)
/signup            → SignUpScreen       (→ /home)
/home              → HomePage           (BottomNav: 0)
/category          → CategoryPage       (BottomNav: 1)
/productListing    → ProductListingPage
/productDetails    → ProductDetailsPage (→ /cart)
/search            → SearchPage
/cart              → CartPage           (→ /checkout)
/checkout          → CheckoutPage       (→ /payment)
/payment           → PaymentPage        (→ /orderTracking)
/wishlist          → WishlistPage       (BottomNav: 2)
/profile           → ProfilePage        (BottomNav: 3, → /settings)
/orderTracking     → OrderTrackingPage
/settings          → SettingsPage
/notifications     → NotificationsPage
```

---

## ✨ Key Features Implemented

- ✅ Animated Splash with gold glow effect
- ✅ 3-slide Onboarding with page indicators
- ✅ Login + Sign Up with form fields
- ✅ Home with hero banner, categories, trending grid, brands
- ✅ Category page with full-width cards
- ✅ Product listing with sort/filter
- ✅ Product detail with size + color selectors
- ✅ Cart with qty controls and order summary
- ✅ Checkout with 3-step indicator + delivery options
- ✅ Payment with card / COD / wallet selection
- ✅ Wishlist with out-of-stock state
- ✅ Profile with saved addresses + payment methods
- ✅ Notifications with unread badges
- ✅ Settings with toggle switches
- ✅ Search with recent + suggestions
- ✅ Order tracking with timeline
- ✅ Maison gold gradient throughout
- ✅ Consistent bottom nav + shared app bar
