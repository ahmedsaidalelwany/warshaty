# Warshaty (ورشتي)

![Warshaty Logo](assets/logo/logo.png)

**Warshaty (ورشتي)** is a high-performance, offline-first motorcycle workshop management software designed specifically for workshop owners, mechanics, and technicians. It streamlines the day-to-day operations of repair shops, helping them manage customers, work orders, inventory, debts, and payments seamlessly without the need for an internet connection.

Built using a modern **Samsung One UI** minimalist aesthetic, Warshaty provides an intuitive, distraction-free, and fully responsive experience on Android across phones, foldables, and tablets. 

The project strictly follows **Clean Architecture** principles to separate concerns, ensuring maximum testability, maintainability, and scalability.

---

## 🌟 Key Features

* **📴 Offline-First Architecture**: Built entirely on a local SQLite database using **Drift**. All your data stays securely on your device, requiring zero internet connectivity.
* **🏍️ Comprehensive Work Orders**: Track repair statuses (Pending, In Progress, Completed, Delivered), add spare parts, calculate labor costs, and record partial or full payments.
* **👥 Unified Customer Management**: Seamlessly manage customer profiles, contact info, and their complete vehicle repair history directly within the Work Orders flow.
* **📦 Inventory Tracking**: Manage spare parts, track quantities, set pricing, and get automatic low-stock alerts. Inventory is intelligently deducted in real-time when parts are added to work orders.
* **💰 Debts & Payments Engine**: Track outstanding balances and customer debts. The smart payment system automatically distributes general customer payments across their oldest unpaid repair orders using atomic database transactions.
* **📱 Samsung One UI Inspired Design**: Clean, modern, and minimalist interface prioritizing usability. Strictly adheres to accessibility guidelines with a highly polished monochromatic aesthetic.
* **📏 Fully Responsive**: Scales flawlessly across all screen sizes (small phones to large tablets) using `flutter_screenutil`.
* **🌍 Bilingual Support**: Full English and Arabic localization with Right-To-Left (RTL) support natively built-in.
* **🌗 Dark & Light Modes**: Seamless switching between system, light, and dark modes.
* **🕒 Time Zone & DST Support**: Built-in support for multiple time zones and a manual Daylight Saving Time (+1 Hour) toggle for precise reporting.
* **💾 Local Backup & Restore**: Export your entire database to a JSON file and restore it whenever needed to prevent data loss.

---

## 🏗️ Architecture & Technology Stack

Warshaty is designed with enterprise-grade **Clean Architecture**. Each feature strictly separates Data, Domain, and Presentation layers, communicating exclusively inward via Use Cases and Repositories.

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **Architecture:** Clean Architecture (Domain, Data, Presentation layers)
* **State Management:** [BLoC / Cubit (flutter_bloc)](https://pub.dev/packages/flutter_bloc)
* **Dependency Injection:** [GetIt](https://pub.dev/packages/get_it)
* **Database / ORM:** [Drift](https://drift.simonbinder.eu/) (SQLite)
* **Routing:** [GoRouter](https://pub.dev/packages/go_router)
* **Reactive Programming:** [RxDart](https://pub.dev/packages/rxdart) (used for Stream aggregations like `Rx.combineLatest4`)
* **Responsive UI:** [flutter_screenutil](https://pub.dev/packages/flutter_screenutil)
* **Localization:** Flutter `intl` package (ARB files)

---

## 🚀 Getting Started

### Prerequisites

* Flutter SDK (3.12.0 or higher)
* Android Studio / VS Code with Flutter extensions
* An Android device or emulator for testing

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/warshaty.git
   cd warshaty
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate required files (Drift & DI):**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## 📂 Project Structure

The project follows a feature-based Clean Architecture structure:

```text
lib/
├── app/                    # Routing (GoRouter) and App Shell configuration
├── core/                   # Core utilities, services, theme, l10n, and shared widgets
│   ├── database/           # Drift SQLite database definition & tables
│   ├── di/                 # Dependency Injection (GetIt) setup (`injection_container.dart`)
│   ├── l10n/               # Localization files (ARB)
│   ├── services/           # Backup, DateTime, Storage services
│   ├── usecases/           # Base UseCase abstractions
│   ├── utils/              # Responsive helpers and extensions
│   └── widgets/            # Reusable UI components (AppButton, AppCard, AppTextField)
├── features/               # Main application features (Each feature implements Clean Architecture)
│   ├── customers/          # Domain, Data, and Presentation for Customers
│   ├── dashboard/          # Domain, Data, and Presentation for Dashboard (Aggregates multiple UseCases)
│   ├── debts/              # Domain, Data, and Presentation for Debts & Payments
│   ├── inventory/          # Domain, Data, and Presentation for Inventory
│   ├── repairs/            # Domain, Data, and Presentation for Work Orders
│   └── settings/           # Presentation for App Preferences
└── main.dart               # Application entry point
```

---

## 🤝 Contribution Guidelines

This project is built adhering to strict minimalist UI guidelines and robust software engineering practices:
1. **Clean Architecture First**: All new business logic must reside in `UseCases` inside the `domain` layer. The `presentation` layer (Cubits) must only ever depend on the `domain` layer, never on the `data` layer (Repositories) directly.
2. **State Management**: `flutter_bloc` (Cubit) is the exclusive state management solution.
3. **Database Integrity**: All cross-table writes must be executed atomically inside a `db.transaction()` (e.g., when a Repair consumes Inventory, or when a Payment reduces Debt).
4. **UI Conventions**: Avoid unnecessary decorations, neon colors, shadows, and loud gradients. Rely heavily on `Theme.of(context)`. Hardcoded sizing is forbidden; always use `.w`, `.h`, `.sp`, and `.r` from `flutter_screenutil`.

---

## 📜 License

© 2026 Warshaty. All rights reserved.
Developed by Ahmed Said Al-Alwani.
