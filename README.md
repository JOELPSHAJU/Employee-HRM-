# HRMSuite - Enterprise Employee Management System

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State_Management-Riverpod_2.x-00599C?style=for-the-badge)
![Architecture](https://img.shields.io/badge/Architecture-Clean_Architecture-42A5F5?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)

A state-of-the-art, feature-rich **Enterprise Human Resource Management System (HRMS)** built with **Flutter**, **Riverpod**, and **Clean Architecture**. Designed with modern glassmorphism UI principles, dark mode, smooth micro-animations, and full role-based access control (RBAC).

---

## ✨ Key Features

### 🔐 1. Authentication & Role-Based Access Control (RBAC)
- Multi-role support (**Admin**, **HR Manager**, **Employee**).
- Role-gated feature visibility (e.g., HR approval workflows, administrative controls).
- Secure persistent session handling.

### 📊 2. Interactive Executive Dashboard
- **Real-Time Overview Metrics**: Present today, staff on leave, pending HR approvals.
- **Quick Clock In / Clock Out**: One-tap attendance status logging.
- **Quick Actions Grid**: One-touch tab switching to team, attendance, leaves, and document management.
- **Activity Log**: Real-time audit timeline of organization activities.

### 👥 3. Employee Directory & Profile Management
- Interactive employee list with live search, department filters (Engineering, Product, Design, HR, Sales, Finance), and pagination.
- Detailed employee profile view with contact info, leave balances, tenure, department metadata, and salary metrics.

### ⏱️ 4. Attendance & Time Tracking
- Monthly calendar grid view with color-coded status indicators (Present, Late, Absent, Half Day, Holiday, Weekend).
- Digital time clock widget with check-in/out timestamps and worked-hours calculation.
- Monthly breakdown statistics and export features.

### 🌴 5. Leave Management & Approval System
- **Employee Portal**: Apply for annual, sick, casual, maternity/paternity, emergency, or unpaid leave with custom date pickers and auto-calculated durations.
- **HR Portal**: Review, approve, or reject leave requests with reason feedback and status tracking.

### 📁 6. Document Center & File Manager
- Grouped file repository (Contracts, Tax Documents, ID Proofs, Performance Reviews).
- File details including upload date, file size, format icons, and privacy locks.
- Action modal for camera scan, image library upload, or PDF document pickers.

### 🔔 7. Notification System
- Categorized notifications (Leave updates, System alerts, HR announcements, Attendance reminders).
- Unread badge counters, time-ago formatting, and mark-all-as-read actions.

---

## 🛠️ Tech Stack & Libraries

| Category | Technology / Library |
|---|---|
| **Framework** | [Flutter SDK](https://flutter.dev) (Dart 3.x) |
| **State Management** | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) ^2.5.1 |
| **Navigation & Routing** | [go_router](https://pub.dev/packages/go_router) ^14.2.0 |
| **Networking & API** | [dio](https://pub.dev/packages/dio) ^5.4.3 + [retrofit](https://pub.dev/packages/retrofit) |
| **UI & Animations** | [flutter_animate](https://pub.dev/packages/flutter_animate), [google_fonts](https://pub.dev/packages/google_fonts), [shimmer](https://pub.dev/packages/shimmer) |
| **Icons & Design** | Material Design 3 + Custom Glassmorphic UI System |
| **Utilities** | `intl`, `uuid`, `timeago`, `equatable` |

---

## 🏗️ Architecture Blueprint

The app adheres strictly to **Clean Architecture** with a **Feature-First** structure:

```
lib/
├── core/
│   ├── constants/       # App-wide constants & mock defaults
│   ├── errors/          # Custom failure handling & exceptions
│   ├── router/          # GoRouter configuration & shell routing
│   ├── theme/           # Color palette, M3 Dark Theme tokens
│   └── utils/           # Date formatters, initials generators
├── features/
│   ├── attendance/      # Models, Providers, & Attendance UI
│   ├── auth/            # Auth logic, RBAC, Login & Profile screens
│   ├── dashboard/       # Dashboard widgets & activity feeds
│   ├── documents/       # File models, document repository UI
│   ├── employees/       # Employee list & detailed profile views
│   ├── leaves/          # Leave submission & HR approval workflows
│   └── notifications/  # Notification state & alert feed
└── shared/
    └── widgets/         # GlassCard, CustomButton, AvatarWidget, StatCard
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.12.0`)
- [Dart SDK](https://dart.dev/get-started) (`>= 3.0.0`)
- Android Studio / Xcode / VS Code with Flutter extension

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/JOELPSHAJU/Employee-HRM-.git
   cd Employee-HRM-
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run code generator (optional if regenerating models)**:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Launch the app**:
   ```bash
   flutter run
   ```

---

## 📱 Roles for Testing

| Role | Demo Credentials | Capabilities |
|---|---|---|
| **Admin / CEO** | `alex.thompson@hrmsuite.com` | Full system access, all approvals, employee editing |
| **HR Manager** | `sarah.chen@hrmsuite.com` | Team management, leave approvals, doc handling |
| **Employee** | `marcus.johnson@hrmsuite.com` | Attendance clocking, personal leaves, doc viewer |

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

Made with ❤️ using **Flutter** and **Clean Architecture**.
