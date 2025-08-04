# NeuraWealth - AI-Powered Financial Management App

A modern, intelligent financial management application built with Flutter and Firebase, designed to help users build wealth through smart budgeting, goal tracking, and AI-powered insights.

## 🎯 Vision

**Target:** 2M+ paid subscribers with high retention and monetization  
**Goal:** Aesthetic excellence, MVP functional, bug-free, and polished

## 🚀 Core Features

### 1. Interactive Onboarding
- Multi-step card-based flow with smooth animations
- Collects income, bills, spending categories, and savings goals
- Data immediately stored in Firestore
- Progressive disclosure for low cognitive load

### 2. Smart Dashboard
- **Net Worth Tracking:** Real-time calculation of assets vs liabilities
- **Monthly Balance:** Income vs allocated budget tracking
- **Category Breakdown:** Color-coded spending analysis
- **AI Insight Card:** Daily personalized financial advice
- **Pull-to-Refresh:** Real-time data updates

### 3. Budget Planner + Goal Pots
- **YNAB-style Budgeting:** Zero-based budget allocation
- **Savings Goals:** Visual progress tracking with animations
- **Monetization:** Paid tier unlocks unlimited pots
- **Smart Categorization:** Automatic spending categorization

### 4. Bill & Subscription Tracker
- **Manual Entry:** Easy bill addition with due date tracking
- **Calendar View:** Visual timeline of upcoming payments
- **Push Notifications:** Reminder system for due bills
- **Monetization:** Paid tier allows auto-import & unlimited bills

### 5. Gamification Layer
- **Badges:** Achievement system for financial milestones
- **Daily Streak:** Consistent usage tracking
- **Micro-animations:** Engaging user interactions
- **Progress Celebrations:** Confetti and celebration effects

## 🎨 Design System

### Visual Identity
- **Primary:** Teal → Deep Blue gradient (`#0F766E` → `#0D9488`)
- **Accents:** Coral Pink (`#FF6B6B`) and Gold (`#FFD93D`)
- **Typography:** Inter or SF Pro for optimal readability
- **UI Elements:** Glassmorphic cards, soft shadows, 2xl border radius

### UX Patterns
- **Whitespace-heavy:** Clean, uncluttered interfaces
- **Intuitive Gestures:** Swipe, long-press interactions
- **Micro-interactions:** Button bounce, shimmer effects, confetti
- **Performance:** Consistent 60fps animations

## 🏗️ Technical Architecture

### State Management
- **Provider Pattern:** Simple, effective state management
- **Future Migration:** Ready for Riverpod or Bloc upgrade

### Firebase Integration
- **Authentication:** Email/password with secure token management
- **Firestore:** Real-time financial data storage
- **Firebase Functions:** AI insight generation (serverless)

### AI Insights
- **Daily Tips:** Actionable financial advice
- **Spending Analysis:** Pattern recognition and recommendations
- **Goal Optimization:** Smart savings suggestions

## 🔒 Fort Knox Protection System

### Pre-Build Auto-Repair
- **iOS Build Fixes:** Automatic `-G` flag removal
- **Podfile Management:** Dependency conflict resolution
- **Framework Linking:** Ensures Flutter.framework is properly linked

### Continuous File Watchdog
- **Background Monitoring:** Non-intrusive file watching
- **Auto-Fix Triggers:** Instant issue resolution
- **Smart Detection:** Only runs when Flutter commands are inactive

### Git Pre-Commit Guard
- **Quality Gates:** Blocks commits with build issues
- **Code Analysis:** Flutter analyze integration
- **Dependency Checks:** Ensures project integrity

## 💰 Monetization Strategy

### Free Tier
- Limited pots (3 savings goals)
- Manual bill entry only
- 1 AI insight per day
- Basic budget categories

### Paid Tier ($9.99/month)
- Unlimited savings pots
- Auto bill import
- 3 AI insights per day
- Priority AI processing
- Advanced analytics
- 14-day free trial

## 📱 Screens & Navigation

### Authentication Flow
1. **Login Screen:** Email/password with sign-up toggle
2. **Onboarding:** Multi-step financial profile setup
3. **Dashboard:** Main app interface

### Core Screens
1. **Dashboard:** Overview with quick actions
2. **Budget:** Category management and spending tracking
3. **Bills:** Payment tracking and reminders
4. **Goals:** Savings progress and contributions

## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK 3.8.1+
- Xcode 14.0+ (for iOS)
- Android Studio (for Android)
- Firebase project

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/neurawealth.git
   cd neurawealth
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project
   - Add iOS and Android apps
   - Download `GoogleService-Info.plist` and `google-services.json`
   - Place them in `ios/Runner/` and `android/app/` respectively

4. **iOS Setup**
   ```bash
   cd ios
   pod install
   cd ..
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

### Fort Knox Protection

The app includes automatic build protection:

```bash
# Run iOS auto-repair before building
./scripts/ios_autofix.sh

# Start the watchdog (optional)
./scripts/ios_watchdog.sh &

# Git pre-commit hooks are automatically installed
```

## 📊 Data Models

### UserProfile
```dart
class UserProfile {
  final String uid;
  final String email;
  final double monthlyIncome;
  final List<BudgetCategory> budgetCategories;
  final List<SavingsGoal> savingsGoals;
  final List<Bill> bills;
  final Map<String, dynamic> spendingData;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final int streakDays;
  final List<String> badges;
  final bool isPremium;
}
```

### BudgetCategory
```dart
class BudgetCategory {
  final String id;
  final String name;
  final double allocated;
  final double spent;
  final String color;
  final String icon;
}
```

### SavingsGoal
```dart
class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final String color;
  final String icon;
}
```

### Bill
```dart
class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String category;
  final bool isRecurring;
  final String? notes;
}
```

## 🔧 Development

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── auth_service.dart         # Firebase authentication
├── auth_wrapper.dart         # Authentication state management
├── firebase_options.dart     # Firebase configuration
├── models/
│   └── user_profile.dart     # Data models
├── services/
│   └── financial_service.dart # Business logic
└── screens/
    ├── login_screen.dart     # Authentication UI
    ├── onboarding_screen.dart # User setup flow
    ├── dashboard_screen.dart  # Main dashboard
    ├── budget_screen.dart    # Budget management
    ├── bills_screen.dart     # Bill tracking
    └── goals_screen.dart     # Savings goals
```

### Key Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: 2.15.1
  firebase_auth: ^4.9.0
  cloud_firestore: 4.9.1
  provider: ^6.1.5
  intl: ^0.20.2
```

## 🚀 Deployment

### iOS
```bash
flutter build ios --release
```

### Android
```bash
flutter build apk --release
```

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Analyze Code
```bash
flutter analyze
```

### Build Verification
```bash
# iOS
flutter build ios --no-codesign

# Android
flutter build apk --debug
```

## 📈 Performance Metrics

### Target KPIs
- **Load Time:** <200ms screen transitions
- **Animation:** 60fps consistent performance
- **Memory:** <100MB app size
- **Battery:** Minimal background usage

### Monitoring
- Firebase Analytics integration
- Crash reporting with Firebase Crashlytics
- Performance monitoring with Firebase Performance

## 🔮 Future Enhancements

### Phase 2 Features
- Google/Apple Sign-In integration
- Bank account linking
- Investment tracking
- Tax optimization
- Family sharing

### Technical Improvements
- Migration to Riverpod/Bloc
- Offline support
- Push notifications
- Deep linking
- Widget support

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and analysis
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support, email support@neurawealth.com or create an issue in this repository.

---

**Built with ❤️ using Flutter and Firebase**
