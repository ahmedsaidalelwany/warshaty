# Warshaty (ورشتي)

![Warshaty Logo](assets/logo.png)

**Warshaty (ورشتي)** is a high-performance, offline-first motorcycle workshop management software designed specifically for workshop owners, mechanics, and technicians. It streamlines the day-to-day operations of repair shops, helping them manage customers, work orders, inventory, debts, and payments seamlessly without the need for an internet connection.

Built using a modern **Samsung One UI** minimalist aesthetic, Warshaty provides an intuitive, distraction-free, and fully responsive experience on Android across phones, foldables, and tablets.

---

## 🌟 Key Features

* **📴 Offline-First Architecture**: Built entirely on a local SQLite database using **Drift**. All your data stays securely on your device, requiring zero internet connectivity.
* **🏍️ Comprehensive Work Orders**: Track repair statuses (Pending, In Progress, Completed, Delivered), add spare parts, calculate labor costs, and record partial or full payments.
* **👥 Unified Customer Management**: Seamlessly manage customer profiles, contact info, and their complete vehicle repair history directly within the Work Orders flow.
* **📦 Inventory Tracking**: Manage spare parts, track quantities, set pricing, and get automatic low-stock alerts. Inventory is intelligently deducted in real-time when parts are added to work orders.
* **💰 Debts & Payments Engine**: Track outstanding balances and customer debts. The smart payment system automatically distributes general customer payments across their oldest unpaid repair orders.
* **📱 Samsung One UI Inspired Design**: Clean, modern, and minimalist interface prioritizing usability. Strictly adheres to accessibility guidelines with a highly polished monochromatic aesthetic.
* **📏 Fully Responsive**: Scales flawlessly across all screen sizes (small phones to large tablets) using `flutter_screenutil`.
* **🌍 Bilingual Support**: Full English and Arabic localization with Right-To-Left (RTL) support natively built-in.
* **🌗 Dark & Light Modes**: Seamless switching between system, light, and dark modes.
* **🕒 Time Zone & DST Support**: Built-in support for multiple time zones and a manual Daylight Saving Time (+1 Hour) toggle for precise reporting.
* **💾 Local Backup & Restore**: Export your entire database to a JSON file and restore it whenever needed to prevent data loss.

---

## 🛠️ Technology Stack

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **State Management:** [Riverpod (flutter_riverpod)](https://riverpod.dev/)
* **Database / ORM:** [Drift](https://drift.simonbinder.eu/) (SQLite)
* **Routing:** [GoRouter](https://pub.dev/packages/go_router)
* **Responsive UI:** [flutter_screenutil](https://pub.dev/packages/flutter_screenutil)
* **Localization:** Flutter `intl` package (ARB files)
* **File Management:** `path_provider`, `file_picker`, `share_plus`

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

3. **Generate required files (Drift & Riverpod):**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## 📂 Project Structure

The project follows a feature-based architecture to maintain scalability and modularity:

```
lib/
├── core/                   # Core utilities, services, theme, l10n, and shared widgets
│   ├── database/           # Drift SQLite database definition & tables
│   ├── l10n/               # Localization files (ARB)
│   ├── services/           # Backup, DateTime, Storage services
│   ├── utils/              # Responsive helpers
│   └── widgets/            # Reusable UI components (AppButton, AppCard, AppTextField)
├── features/               # Main application features
│   ├── customers/          # Customer directory and details
│   ├── dashboard/          # Home screen, metrics, quick actions
│   ├── debts/              # Debt tracking and payment recording
│   ├── inventory/          # Spare parts and stock management
│   ├── repairs/            # Work orders, repair creation, status updates
│   └── settings/           # App preferences, backups, and DST toggle
└── main.dart               # Application entry point
```

---

## 🤝 Contribution Guidelines

This project was built adhering to strict minimalist and functional UI guidelines:
1. Avoid unnecessary decorations, neon colors, shadows, and loud gradients.
2. Rely heavily on `Theme.of(context)` to maintain a cohesive palette.
3. Hardcoded sizing is forbidden; always use `.w`, `.h`, `.sp`, and `.r` from `flutter_screenutil`.

---

## 📜 License

© 2026 Warshaty. All rights reserved.
Developed by Ahmed Said Al-Alwani.
