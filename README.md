# 💰 FinTrack Pro

<div align="center">

![iOS](https://img.shields.io/badge/iOS-18.2+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.0-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Latest-green.svg)
![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)

**A modern iOS financial tracking application built with Clean Architecture**

[Features](#-features) • [Architecture](#-architecture) • [Installation](#-installation) • [Screenshots](#-screenshots)

</div>

---

## 📋 Table of Contents

- [About](#-about)
- [Features](#-features)
- [Architecture](#-architecture)
- [Technologies](#-technologies)
- [Project Structure](#-project-structure)
- [Installation](#-installation)
- [Usage](#-usage)
- [Screenshots](#-screenshots)
- [Learning Outcomes](#-learning-outcomes)
- [Internship Report](#-internship-report)
- [Author](#-author)

---

## 📖 About

**FinTrack Pro** is an enterprise-level iOS application prototype developed as part of an internship practice at Bank CenterCredit. The application demonstrates modern iOS development practices using Clean Architecture principles combined with MVVM pattern.

The app allows users to:
- ✅ Authenticate and manage user sessions
- ✅ Create, edit, and delete financial transactions
- ✅ Categorize income and expenses
- ✅ View comprehensive financial summaries
- ✅ Analyze spending statistics by category
- ✅ Manage profile and application settings

---

## ✨ Features

### 🔐 Authentication Module
- User registration and login
- Secure session management
- User profile management

### 📊 Dashboard Module
- Real-time financial balance overview
- Total income and expenses summary
- Recent transactions display
- Quick access to key metrics

### 💳 Transactions Module
- Create new transactions (income/expense)
- Edit existing transactions
- Delete transactions with swipe gesture
- Categorize transactions
- Date-based transaction grouping
- Full CRUD operations

### 📈 Analytics Module
- Financial summary statistics
- Category-based spending analysis
- Monthly overview charts
- Visual spending breakdown
- Percentage calculations by category

### 👤 Profile Module
- User information display
- Application settings
- Currency preferences
- Notification settings
- About section

---

## 🏗️ Architecture

The application follows **Clean Architecture** principles combined with **MVVM** pattern, ensuring:

- ✅ **Separation of Concerns**: Clear boundaries between layers
- ✅ **Testability**: Business logic independent of UI
- ✅ **Scalability**: Easy to extend and maintain
- ✅ **Maintainability**: Well-structured codebase

### Architecture Layers

```
┌─────────────────────────────────────┐
│     Presentation Layer (SwiftUI)     │
│  ┌──────────┐  ┌──────────┐        │
│  │  Views   │  │ ViewModels│        │
│  └──────────┘  └──────────┘        │
└─────────────────────────────────────┘
              ↕
┌─────────────────────────────────────┐
│        Domain Layer (Business)      │
│  ┌──────────┐  ┌──────────┐        │
│  │  Models  │  │ UseCases │        │
│  └──────────┘  └──────────┘        │
│  ┌──────────────────────────┐      │
│  │  Repository Protocols    │      │
│  └──────────────────────────┘      │
└─────────────────────────────────────┘
              ↕
┌─────────────────────────────────────┐
│         Data Layer (Storage)        │
│  ┌──────────┐  ┌──────────┐        │
│  │Repositories│ │ Services │        │
│  └──────────┘  └──────────┘        │
└─────────────────────────────────────┘
```

### Layer Responsibilities

#### **Presentation Layer**
- SwiftUI Views for user interface
- ViewModels for UI state management
- User interaction handling
- Navigation flow

#### **Domain Layer**
- Business models (User, Transaction, Category)
- Use Cases (business logic)
- Repository protocols (interfaces)
- Independent of UI and data sources

#### **Data Layer**
- Repository implementations
- Storage services (UserDefaults)
- Data persistence
- Future backend API integration ready

---

## 🛠️ Technologies

| Technology | Version | Purpose |
|------------|---------|---------|
| **Swift** | 5.0+ | Programming language |
| **SwiftUI** | Latest | UI framework |
| **Combine** | Built-in | Reactive programming |
| **UserDefaults** | Built-in | Local data storage |
| **Charts** | SwiftUI Charts | Data visualization |

### Key Frameworks & Patterns

- **SwiftUI**: Modern declarative UI framework
- **MVVM**: Model-View-ViewModel pattern
- **Clean Architecture**: Layered architecture approach
- **Async/Await**: Modern concurrency
- **@Published/@StateObject**: State management
- **NavigationStack**: Modern navigation

---

## 📁 Project Structure

```
taskflow/
├── taskflow/
│   ├── Core/
│   │   └── AppContainer.swift              # Dependency injection container
│   │
│   ├── Domain/                              # Business Logic Layer
│   │   ├── Models/
│   │   │   ├── User.swift                  # User model
│   │   │   ├── Transaction.swift           # Transaction model
│   │   │   └── Category.swift              # Category model
│   │   ├── Repositories/
│   │   │   ├── AuthRepository.swift        # Auth repository protocol
│   │   │   └── TransactionRepository.swift # Transaction repository protocol
│   │   └── UseCases/
│   │       ├── AuthUseCase.swift           # Authentication business logic
│   │       ├── TransactionUseCase.swift    # Transaction business logic
│   │       └── AnalyticsUseCase.swift     # Analytics business logic
│   │
│   ├── Data/                                # Data Layer
│   │   ├── Repositories/
│   │   │   ├── AuthRepositoryImpl.swift    # Auth repository implementation
│   │   │   └── TransactionRepositoryImpl.swift # Transaction repository implementation
│   │   └── Services/
│   │       └── StorageService.swift        # UserDefaults storage service
│   │
│   ├── Presentation/                        # Presentation Layer (UI)
│   │   ├── Authentication/
│   │   │   ├── AuthViewModel.swift         # Auth view model
│   │   │   ├── LoginView.swift            # Login screen
│   │   │   └── RegisterView.swift         # Registration screen
│   │   ├── Dashboard/
│   │   │   ├── DashboardViewModel.swift    # Dashboard view model
│   │   │   └── DashboardView.swift        # Dashboard screen
│   │   ├── Transactions/
│   │   │   ├── TransactionsViewModel.swift # Transactions view model
│   │   │   ├── TransactionsView.swift     # Transactions list screen
│   │   │   ├── AddTransactionView.swift   # Add transaction screen
│   │   │   ├── EditTransactionView.swift  # Edit transaction screen
│   │   │   └── TransactionDetailView.swift # Transaction details screen
│   │   ├── Analytics/
│   │   │   ├── AnalyticsViewModel.swift   # Analytics view model
│   │   │   └── AnalyticsView.swift        # Analytics screen
│   │   └── Profile/
│   │       ├── ProfileViewModel.swift      # Profile view model
│   │       └── ProfileView.swift         # Profile screen
│   │
│   ├── Assets.xcassets/                     # App icons and colors
│   ├── ContentView.swift                    # Root navigation view
│   └── taskflowApp.swift                    # App entry point
│
├── screenshots/                              # Application screenshots
│   ├── login.png                           # Login screen
│   ├── dashboard.png                       # Dashboard screen
│   ├── transaction.png                     # Transactions screen
│   └── analytics.png                       # Analytics screen
│
└── README.md                                 # Project documentation
```

---

## 🚀 Installation

### Prerequisites

- **Xcode** 16.2 or later
- **iOS** 18.2+ deployment target
- **macOS** 14.0+ (for development)
- **Swift** 5.0+

### Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd taskflow
   ```

2. **Open the project**
   ```bash
   open taskflow.xcodeproj
   ```

3. **Select simulator**
   - Choose **iPhone 16 Pro Max** simulator (as specified)

4. **Build and Run**
   - Press `⌘ + R` or click the Run button
   - The app will launch in the simulator

### Configuration

No additional configuration required. The app uses in-memory storage with UserDefaults for data persistence.

---

## 💻 Usage

### First Launch

1. **Register a new account**
   - Tap "Sign Up" on the login screen
   - Enter your name, email, and password
   - Tap "Sign Up"

2. **Sign In**
   - Enter your email and password
   - Tap "Sign In"

### Adding Transactions

1. Navigate to **Transactions** tab
2. Tap the **+** button
3. Select transaction type (Income/Expense)
4. Enter amount, category, description, and date
5. Tap **Save**

### Viewing Analytics

1. Navigate to **Analytics** tab
2. View financial summary
3. Check category spending breakdown
4. Review monthly overview charts

### Managing Profile

1. Navigate to **Profile** tab
2. View user information
3. Access **Settings** for preferences
4. Sign out when needed

---

## 📸 Screenshots

<div align="center">

### 🔐 Authentication
![Login Screen](screenshots/login.png)
*Login and registration screens with modern UI design*

### 📊 Dashboard
![Dashboard](screenshots/dashboard.png)
*Financial overview showing total balance, income, expenses, and recent transactions*

### 💳 Transactions
![Transactions](screenshots/transaction.png)
*Transaction list with category grouping, swipe to delete, and detailed transaction management*

### 📈 Analytics
![Analytics](screenshots/analytics.png)
*Comprehensive spending statistics, category breakdown, and monthly overview*

</div>

> **Note**: All screenshots were captured on iPhone 16 Pro Max simulator. The app demonstrates a clean, modern UI following iOS design guidelines.

---

## 🎓 Learning Outcomes

This project demonstrates:

- ✅ **Clean Architecture** implementation
- ✅ **MVVM** pattern with SwiftUI
- ✅ **Dependency Injection** using AppContainer
- ✅ **Async/Await** for asynchronous operations
- ✅ **State Management** with @Published and @StateObject
- ✅ **Modular Design** with separate feature modules
- ✅ **Repository Pattern** for data abstraction
- ✅ **Use Cases** for business logic separation
- ✅ **SwiftUI Best Practices** for modern iOS development

---

## 📝 Internship Report

### Practice Objective

The objective of this internship was to gain practical experience in enterprise-level iOS development, apply Clean Architecture principles, and build a scalable mobile application using modern Apple technologies.

### Base of Practice

**Bank CenterCredit**

### Student Information

- **Name**: Zhangozy Nurgazy
- **Group**: 3f-3
- **Project**: FinTrack Pro

### Results Achieved

- ✅ Developed a working MVP with modular structure
- ✅ Implemented authentication flow and root navigation
- ✅ Created transaction management system
- ✅ Applied Clean Architecture principles
- ✅ Structured project for future backend integration
- ✅ Uploaded source code to GitHub

### Conclusion

This internship strengthened knowledge of iOS development and system architecture. The project demonstrates ability to build structured, maintainable, and production-oriented iOS applications using modern development practices.

---

## 👨‍💻 Author

**Zhangozy Nurgazy**

- **Group**: 3f-3
- **Institution**: [Your Institution]
- **Base of Practice**: Bank CenterCredit
- **Project**: FinTrack Pro

---

## 📄 License

This project is developed as part of an internship practice report. All rights reserved.

---

## 🙏 Acknowledgments

- **Bank CenterCredit** for providing the internship opportunity
- **Apple** for SwiftUI and modern iOS development tools
- **Clean Architecture** principles by Robert C. Martin

---

<div align="center">

**Built with ❤️ using SwiftUI and Clean Architecture**

*FinTrack Pro - Your Personal Finance Manager*

</div>
