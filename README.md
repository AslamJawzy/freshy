# FRESHY 🍹 – Juice Bar App

CI6330 Mobile Application Development – Coursework 2
Project area: **2 – Food and Drink** · Student: **Aslam**

FRESHY lets customers look at a juice bar's menu, place juice orders
(size, sugar level, ice, quantity, note), then edit or cancel them while
they're still *Pending*. It works offline too: the menu is saved on the
phone, and orders made without internet are sent automatically later.

---

## 1. Features

| Screen | What it does |
|---|---|
| Splash | Logo, then Home (if logged in) or Login |
| Login / Register | Firebase email + password, with form validation |
| **Tab 1 – Home** | Greeting, Juice of the day, summary (orders, waiting to sync, favourites) |
| **Tab 2 – Menu** | Juice list, **search**, **category filter**, ❤️ button |
| **Tab 3 – My Orders** | All orders with status, total and 💵 Cash on pickup, **Edit**, **Cancel**, **Sync now** |
| **Tab 4 – Profile** | User details, **Dark mode**, **Favourites list**, Logout |
| Juice Details | Big icon, description, price, ❤️, "Order this juice" |
| Make / Edit Order | Size + sugar selectors, ice, quantity, note, live total + price breakdown, "Payment: Cash on pickup" |

**CRUD (orders):** Create = POST · Read = GET · Update = PUT · Delete = DELETE

**Special features:** ⭐ Favourite juices · ⭐ Dark mode

**Custom components:** `JuiceAvatar`, `JuiceCard`, `OptionSelector`,
`QuantityStepper`, `StatusBadge`, `OfflineBanner` (in `lib/ui/widgets`).

---

## 2. Firebase setup (one time)

1. https://console.firebase.google.com → **Add project** → `freshy`.
2. **Build → Authentication → Get started → Email/Password → Enable.**
3. **Build → Realtime Database → Create database → Start in test mode.**
4. Data tab → ⋮ → **Import JSON** → choose `freshy_firebase_data.json`
   (in this folder). You should see 10 juices under `menu`.
5. Open `lib/core/constants.dart` and paste:
   - `databaseUrl` – the link at the top of the Data tab (no `/` at the end)
   - `apiKey` – ⚙️ Project settings → General → **Web API Key**

> Test mode rules stop working after 30 days. Before that, change the
> rules in the **Rules** tab to:
> ```json
> { "rules": { ".read": true, ".write": true } }
> ```
> (fine for a coursework demo, not for a real shop).

---

## 3. Run in Android Studio

1. **File → Open** → choose the `freshy` folder.
2. Open `pubspec.yaml` → click **Pub get**.
3. Start an emulator (Device Manager → ▶) or connect your phone.
4. Press **Run ▶** on `lib/main.dart`.
5. Tap **Register**, make an account, and start ordering.

If Gradle shows errors because your Flutter version is different, run this in the Terminal:
```
flutter clean
flutter create --org com.aslam --platforms android .
flutter pub get
```
Then check that `android/app/src/main/AndroidManifest.xml` still has
`<uses-permission android:name="android.permission.INTERNET" />`.

**Run the tests:** `flutter test` (10 tests).

**Release APK (for the submission):**
```
flutter build apk --release
```
The file is at `build/app/outputs/flutter-apk/app-release.apk`.
Upload it to Google Drive → Share → *Anyone with the link – Viewer*.

---

## 4. How to demo offline mode

1. Open the app once with internet (the menu gets saved).
2. Turn on **Airplane mode**.
3. Menu still works (yellow "Offline" bar). Place an order → it says
   "saved and will be sent later", and in My Orders it shows **Waiting to sync**.
4. Turn Airplane mode off → My Orders → **Sync now** (or pull down to refresh).
   The order appears in the Firebase console.

**Conflict demo:** in the Firebase console change an order's `status`
from `Pending` to `Preparing`. In the app, pull to refresh: the Edit and
Cancel buttons disappear. If the app still had the old data, the server
check refuses with "this order is already Preparing".

---

## 5. Folder structure (MVVM)

```
lib/
├── main.dart              App start, ProviderScope, light/dark theme
├── core/                  constants (Firebase keys), theme, validators, AppException
├── data/                  MODEL layer
│   ├── models/            Juice, JuiceOrder, AppUser (fromJson / toJson)
│   ├── services/          ApiService (http + error handling), LocalStorage
│   └── repositories/      Auth, Menu, Order (online/offline decisions)
├── providers/             VIEWMODEL layer (Riverpod)
└── ui/                    VIEW layer
    ├── screens/           all screens and tabs
    └── widgets/           custom reusable components
```

