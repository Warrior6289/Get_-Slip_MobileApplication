---
name: Get Slip MVP Plan
overview: "Build the Get Slip receipt-rewards app as a local-first Flutter MVP: all UI screens from your design, real camera/gallery capture, on-device OCR parsing, local points ledger, and simulated cash redemption — no backend required for v1."
todos:
  - id: foundation
    content: Set up theme, folder structure, Hive local storage, models, AppProvider, and go_router shell with bottom nav
    status: in_progress
  - id: main-tabs
    content: Build Home, My Receipts, Rewards, and Account screens with shared widgets and seeded demo data
    status: pending
  - id: scan-flow
    content: Implement camera/gallery capture, ML Kit OCR, receipt parser, Review screen, submit logic, and success screen
    status: pending
  - id: secondary-screens
    content: Add Points Activity, Invite Friends, How It Works onboarding, and account sub-navigation
    status: pending
  - id: platform-polish
    content: Configure Android/iOS permissions, empty/loading states, and basic tests for parser + points service
    status: pending
isProject: false
---

# Get Slip Mobile App — Implementation Plan

## Goal

Deliver a working Flutter app that matches your UI/UX design where users can:
1. Scan or upload receipts via camera/gallery
2. Review OCR-extracted receipt data and submit
3. Earn and track points locally
4. Redeem points for PayPal-style cash rewards (simulated locally)
5. Browse receipts, activity, account, and referral screens

**Constraints from your choices:** local storage only (no Supabase/API yet), and v1 includes **real camera + OCR** (not static mock UI).

---

## Architecture

```mermaid
flowchart TD
    subgraph ui [UI Layer]
        Shell[BottomNavShell]
        Home[HomeScreen]
        Scan[ScanReceiptScreen]
        Review[ReviewReceiptScreen]
        Success[ReceiptAcceptedScreen]
        Receipts[MyReceiptsScreen]
        Rewards[RewardsScreen]
        Account[AccountScreen]
    end

    subgraph state [State Layer]
        AppState[AppStateProvider]
    end

    subgraph services [Services]
        Storage[LocalStorageService]
        Camera[CameraService]
        OCR[ReceiptOcrService]
        Points[PointsService]
    end

    subgraph data [Local Data]
        Hive[(Hive DB)]
        Files[(Receipt Images)]
        Prefs[(SharedPreferences)]
    end

    Shell --> Home
    Home --> Scan
    Scan --> OCR
    OCR --> Review
    Review --> Points
    Points --> Storage
    Storage --> Hive
    Storage --> Files
    AppState --> Storage
    AppState --> Points
    Camera --> Scan
```

### Folder structure (new under [`lib/`](lib/))

```
lib/
  main.dart
  app.dart                          # MaterialApp + theme + router
  core/
    theme/app_theme.dart            # Purple/gold design tokens
    constants/app_colors.dart
    constants/app_strings.dart
    utils/date_formatters.dart
    utils/receipt_parser.dart       # Regex/heuristics on OCR text
  models/
    user_profile.dart
    receipt.dart
    receipt_item.dart
    points_transaction.dart
    reward_tier.dart
  services/
    local_storage_service.dart      # Hive + path_provider
    camera_service.dart
    receipt_ocr_service.dart        # google_mlkit_text_recognition
    points_service.dart
  providers/app_provider.dart       # ChangeNotifier for global state
  router/app_router.dart            # go_router routes
  screens/
    shell/main_shell.dart           # Bottom nav: Home | Receipts | Rewards | Account
    home/home_screen.dart
    scan/scan_receipt_screen.dart
    review/review_receipt_screen.dart
    success/receipt_accepted_screen.dart
    receipts/my_receipts_screen.dart
    activity/points_activity_screen.dart
    rewards/rewards_screen.dart
    account/account_screen.dart
    invite/invite_friends_screen.dart
    onboarding/how_it_works_screen.dart
  widgets/
    points_card.dart
    reward_progress_bar.dart
    scan_cta_card.dart
    receipt_list_tile.dart
    store_logo_avatar.dart
    primary_button.dart
    section_header.dart
```

Replace the default counter app in [`lib/main.dart`](lib/main.dart) with this structure.

---

## Design System (match your mockups)

Extract from the uploaded design:

| Token | Value |
|-------|-------|
| Primary purple | `#6B4EFF` (approx. from mockups) |
| Gold accent | `#F5A623` for points/coins |
| Background | `#F5F5F7` light grey |
| Cards | White, 16px radius, soft shadow |
| Typography | Material default + bold headings for points |
| Bottom nav | 4 tabs: Home, Receipts, Rewards, Account |

Build a single [`core/theme/app_theme.dart`](lib/core/theme/app_theme.dart) so all screens stay consistent with the design.

---

## Screen-by-Screen Mapping

| Design screen | Route | Key behavior |
|---------------|-------|--------------|
| Home | `/home` | Points card, $25 reward progress, scan CTA, recent activity |
| Scan Receipt | `/scan` | Live camera preview, flash toggle, shutter, gallery picker |
| Review Receipt | `/review` | Editable store/date/total/items parsed from OCR |
| Receipt Accepted | `/success` | Confetti-style success, points earned, updated balance |
| My Receipts | `/receipts` | Tabs: All / Pending / Processed, grouped by month |
| Points Activity | `/activity` | Full points ledger |
| Rewards | `/rewards` | PayPal tiers ($5/$10/$25), redeem if enough points |
| Account | `/account` | Profile, payment info, settings, logout (local reset) |
| Invite Friends | `/invite` | Referral code + share link via `share_plus` |
| How It Works | `/how-it-works` | 3-step onboarding explainer |

**Note:** Your idea of "buy something with points" is **not in the current design**. v1 will implement cash redemption only; marketplace/shopping can be a v2 module once backend exists.

---

## Local Data Model

**User profile** (SharedPreferences + Hive):
- name, email, avatar placeholder, referral code, PayPal email, total points

**Receipt** (Hive):
- id, image path, store name, date, subtotal, tax, total, status (`pending` | `processed`), points earned, items[]

**Points transaction** (Hive):
- id, type (`earned` | `redeemed` | `referral`), amount, receiptId?, description, timestamp

**Reward tiers** (constants):
- 5,000 pts → $5, 10,000 pts → $10, 25,000 pts → $25

**Points rules (v1, simple):**
- Earn `round(total * 100)` points per receipt (e.g., $12.54 → 1,254 pts), or minimum 500 pts — configurable constant
- Redemption deducts points and creates a `redeemed` transaction (simulated payout, no real PayPal API in v1)

Receipt images saved to app documents directory via `path_provider`.

---

## Receipt Scan + OCR Flow

```mermaid
sequenceDiagram
    participant User
    participant ScanScreen
    participant Camera
    participant OCR
    participant Parser
    participant ReviewScreen
    participant Storage

    User->>ScanScreen: Tap scan CTA
    ScanScreen->>Camera: Open camera or gallery
    Camera-->>ScanScreen: Image file
    ScanScreen->>OCR: Extract text (ML Kit)
    OCR-->>Parser: Raw text blocks
    Parser-->>ReviewScreen: store, date, total, items (best effort)
    User->>ReviewScreen: Edit fields if needed
    User->>ReviewScreen: Submit Receipt
    ReviewScreen->>Storage: Save receipt + image + award points
    ReviewScreen->>User: Navigate to success screen
```

**Packages:**
- `camera` — live preview + capture
- `image_picker` — gallery fallback
- `google_mlkit_text_recognition` — on-device OCR
- `permission_handler` — camera/storage permissions

**Parsing strategy** ([`core/utils/receipt_parser.dart`](lib/core/utils/receipt_parser.dart)):
- Detect store name from first few non-empty lines
- Match date patterns (`MM/DD/YYYY`, etc.)
- Find `TOTAL` / `AMOUNT DUE` line for total
- Extract line items with price regex (`item name ... $X.XX`)
- OCR is imperfect — Review screen always allows manual edits before submit

---

## Dependencies to add ([`pubspec.yaml`](pubspec.yaml))

```yaml
dependencies:
  go_router: ^14.x
  provider: ^6.x
  hive: ^2.x
  hive_flutter: ^1.x
  path_provider: ^2.x
  shared_preferences: ^2.x
  camera: ^0.11.x
  image_picker: ^1.x
  google_mlkit_text_recognition: ^0.14.x
  permission_handler: ^11.x
  intl: ^0.19.x
  share_plus: ^10.x
  uuid: ^4.x
```

**Platform config:**
- Android: camera + storage permissions in [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml)
- iOS: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` in [`ios/Runner/Info.plist`](ios/Runner/Info.plist)

---

## Implementation Phases

### Phase 1 — Foundation (Day 1)
- App theme, colors, shared widgets (`PointsCard`, `PrimaryButton`, `RewardProgressBar`)
- Models + Hive adapters + `LocalStorageService` with seed demo data (Walmart/Target/Safeway receipts matching mockups)
- `AppProvider` for user points, receipts, transactions
- `go_router` + `MainShell` bottom navigation

### Phase 2 — Main Tab Screens (Day 1–2)
- **Home:** points card, progress to $25 reward, scan CTA, recent activity list
- **My Receipts:** tab filter + month grouping
- **Rewards:** tier list, redeem dialog, insufficient-points handling
- **Account:** profile header, menu rows, navigation to sub-screens

### Phase 3 — Scan Pipeline (Day 2–3)
- Camera screen with viewfinder overlay, flash, gallery button
- OCR service + receipt parser
- Review screen with editable fields + item list
- Submit → save locally → calculate points → success screen

### Phase 4 — Secondary Screens + Polish (Day 3)
- Points Activity, Invite Friends (copy/share code), How It Works
- Empty states, loading states during OCR
- First-launch onboarding flag → show How It Works once
- Widget tests for parser + points logic

---

## Seed Data (for demo parity with design)

Pre-load local DB on first launch with:
- User: Sarah Johnson, 12,540 pts, referral code `SARAHJ`
- 3 processed receipts (Walmart, Target, Safeway) from July 2026
- 1 pending receipt
- Reward progress toward 25,000 pts milestone

This makes the app look like your mockups immediately while still supporting real new scans.

---

## Out of Scope for v1 (planned later)

- Backend sync (Supabase/Firebase)
- Real PayPal payout API
- Admin receipt verification dashboard
- Marketplace / shop-with-points feature
- Push notifications
- User authentication (email/password, OAuth)

When you're ready for v2, local Hive models map cleanly to Supabase tables (`users`, `receipts`, `points_ledger`, `redemptions`).

---

## Success Criteria

- App launches into Home with design-matching UI and seeded data
- Bottom nav switches between all 4 main tabs
- User can capture/upload a receipt, see OCR results on Review, submit, and earn points
- Points balance and activity update immediately (persisted locally)
- User can redeem a reward tier when points are sufficient
- All 10 design screens are reachable and visually aligned with mockups
