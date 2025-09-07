# 🏥 HealthGPT - AI-Powered Healthcare Assistant

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://android.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

A comprehensive Flutter-based healthcare application that provides AI-powered health consultations, emergency services, and multilingual support. Built for the Smart India Hackathon (SIH) 2025.

## 🌟 Features

### 🤖 AI-Powered Chat Interface
- Intelligent health consultation system
- Real-time symptom analysis
- Medical advice and recommendations
- Interactive chat with health assistant

### 🌍 Multilingual Support
- **8 Languages Supported**: English, Hindi, Spanish, French, German, Chinese, Japanese, Arabic
- Interactive language selector with search functionality
- Native script display with country flags
- Smooth animations and responsive design

### 🚨 Emergency Services
- Quick access to emergency contacts
- Location-based emergency services
- One-tap calling functionality
- GPS integration for nearest healthcare centers

### 📱 Modern UI/UX
- **Material 3 Design** with dark theme
- Smooth animations and transitions
- Responsive design for all screen sizes
- Professional gradient backgrounds
- Interactive elements with ripple effects

### 🎯 Quick Actions
- Symptom checker
- Disease prevention tips
- Nearest healthcare center locator
- Health tips and recommendations

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK / Xcode (for iOS)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/vermakarsh/HeathGpt.git
   cd HeathGpt/frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

4. **Build APK (Release)**
   ```bash
   flutter build apk --release --no-tree-shake-icons
   ```

## 📁 Project Structure

```
frontend/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/                  # All screen widgets
│   │   ├── splash_screen.dart    # App splash screen
│   │   ├── onboarding_screen.dart# Welcome/onboarding
│   │   ├── language_selector_screen.dart # Language selection
│   │   ├── chat_screen.dart      # Main chat interface
│   │   ├── quick_menu_screen.dart# Quick actions menu
│   │   ├── emergency_screen.dart # Emergency services
│   │   └── login_screen.dart     # User authentication
│   ├── utils/                    # Utility classes
│   │   ├── activity_logger.dart  # App analytics
│   │   ├── app_animations.dart   # Animation utilities
│   │   ├── location_service.dart # GPS services
│   │   └── permission_handler.dart# Permission management
│   └── widgets/                  # Reusable widgets
│       └── location_emergency_widget.dart
├── android/                      # Android-specific code
├── ios/                          # iOS-specific code
└── pubspec.yaml                  # Dependencies
```

## 🎨 Key Features Implemented

### ✅ **Navigation System**
- **Double Back to Exit**: Prevents accidental app closure
- **Seamless Transitions**: Smooth navigation between screens
- **English Labels**: All navigation converted from Hindi to English

### ✅ **Language Selector**
- **Search Functionality**: Real-time filtering of languages
- **Animated UI**: Smooth transitions and selections
- **Professional Design**: Flag emojis and native script display
- **Responsive Interactions**: Touch feedback with InkWell effects

### ✅ **Chat Interface**
- **AI Integration Ready**: Structured for AI model integration
- **Message History**: Persistent chat conversations
- **Quick Actions**: Pre-defined health queries
- **Typing Indicators**: Enhanced user experience

### ✅ **Emergency Features**
- **Location Services**: GPS-based emergency contacts
- **Quick Dial**: One-tap emergency calling
- **Healthcare Locator**: Find nearest medical facilities

## 🛠️ Technical Highlights

### **Architecture**
- **Clean Architecture**: Separation of concerns
- **State Management**: StatefulWidget with proper lifecycle
- **Responsive Design**: Adaptive layouts for all devices

### **Performance**
- **Optimized Builds**: Tree-shaking and code splitting
- **Smooth Animations**: 60fps animations with proper curves
- **Memory Management**: Efficient resource handling

### **Security**
- **Permission Handling**: Proper Android/iOS permissions
- **Data Privacy**: Local data storage with encryption ready

## 📱 Screenshots & Demo

The app features:
- **Dark Theme**: Modern, eye-friendly interface
- **Gradient Backgrounds**: Professional visual appeal
- **Animated Transitions**: Smooth 300ms animations
- **Material Design**: Following Google's design guidelines

## 🔧 Build Information

- **Target SDK**: Android 11+ (API Level 30+)
- **Min SDK**: Android 5.0+ (API Level 21+)
- **Architecture**: ARM64, ARMv7
- **Build Type**: Release APK (~21.5MB)

## 🚀 Future Enhancements

- [ ] AI Model Integration (GPT/Gemini)
- [ ] Voice Chat Support
- [ ] Offline Mode
- [ ] Health Data Sync
- [ ] Prescription Management
- [ ] Telemedicine Integration
- [ ] Wearable Device Support

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Karsh Verma**
- GitHub: [@vermakarsh](https://github.com/vermakarsh)
- Repository: [HeathGpt](https://github.com/vermakarsh/HeathGpt)

## 🏆 Acknowledgments

- Built for **Smart India Hackathon (SIH) 2025**
- Flutter Community for excellent documentation
- Material Design Team for design guidelines
- Open source contributors

---

## 📞 Support

For support, email [support@healthgpt.com](mailto:support@healthgpt.com) or join our Slack channel.

---

**Made with ❤️ for better healthcare accessibility**
