# 🗳️ VoteHub - Group Voting App

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=flat-square&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

A modern mobile voting application for group voting scenarios. Multiple users can vote from a single device with voter verification and real-time results.

## ✨ Features

- ✅ Multi-user voting from one device
- ✅ Unique voter ID verification
- ✅ Create parties with emojis or custom images
- ✅ Real-time results with charts
- ✅ Modern gradient UI with smooth animations
- ✅ Offline-first, no backend required

## 🚀 Quick Start

```bash
# Clone repository
git clone https://github.com/Dattatrey13/votehub.git
cd votehub

# Install dependencies
flutter pub get

# Run app
flutter run
```

## 📦 Dependencies

Add to `pubspec.yaml`:

```yaml
dependencies:
  image_picker: ^1.0.5
  emoji_picker_flutter: ^1.6.3
```

## 📱 Usage

**For Voters:**
1. Enter name and voter ID
2. Select party and vote
3. View confirmation

**For Admins:**
1. Create parties with emoji/image
2. Monitor voting stats
3. View live results

## 🏗️ Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   ├── themes/
│   └── routes.dart
├── models/
│   ├── voter_model.dart
│   └── party_model.dart
├── services/
│   └── vote_service.dart
├── views/
│   ├── splash_screen.dart
│   ├── voter_entry_screen.dart
│   ├── home_screen.dart
│   ├── create_party_screen.dart
│   ├── thank_you_screen.dart
│   └── results_screen.dart
└── widgets/
    ├── party_card.dart
    └── custom_button.dart
```

## 🎨 Key Screens

| Screen | Description |
|--------|-------------|
| **Splash** | Animated intro |
| **Voter Entry** | Register voters with unique ID |
| **Home** | View parties and cast vote |
| **Create Party** | Add parties with emoji/image picker |
| **Results** | Live voting results with charts |

## 🔧 Platform Setup

**Android** - Add to `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

**iOS** - Add to `Info.plist`:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Access photos for party logos</string>
```

## 📊 Build & Deploy

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release
```

## 👨‍💻 Developer

**Dattatrey Joshi**  
Full Stack Developer | Flutter Enthusiast

[![GitHub](https://img.shields.io/badge/GitHub-Dattatrey13-black?style=flat-square&logo=github)](https://github.com/Dattatrey13)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-dattatreyjoshi13-blue?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/dattatreyjoshi13)
[![Portfolio](https://img.shields.io/badge/Portfolio-Visit-orange?style=flat-square)](https://portfoliodj.vercel.app/)
[![Email](https://img.shields.io/badge/Email-Contact-red?style=flat-square&logo=gmail)](mailto:dattatreyjoshi0013@gmail.com)

📧 dattatreyjoshi0013@gmail.com  
🌐 [portfoliodj.vercel.app](https://portfoliodj.vercel.app/)  
💼 [linkedin.com/in/dattatreyjoshi13](https://www.linkedin.com/in/dattatreyjoshi13)

## 🤝 Contributing

Contributions welcome! Fork, create feature branch, and submit PR.

## 📄 License

MIT License - Copyright (c) 2024 Dattatrey Joshi

## 🙏 Support

⭐ Star this repo if you find it helpful!

---

<div align="center">
Made with ❤️ by Dattatrey Joshi
</div>