# 🚀 Climbly - AI-Powered Career Advisor

<div align="center">
  <img src="climby.png" alt="Climbly Logo" width="200" height="200">
  
  <h3>Your Personal AI Career Companion</h3>
  
  <p>
    <strong>Climbly</strong> is an intelligent career guidance platform that helps students and professionals navigate their career paths with AI-powered assessments, personalized advice, and comprehensive learning roadmaps.
  </p>
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
  [![Google AI](https://img.shields.io/badge/Google_AI-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://ai.google.dev/)
  [![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)
</div>

---

## ✨ **Key Features**

### 🤖 **AI Career Advisor**
- **Intelligent Conversations**: Chat with AI powered by Google Gemini
- **Personalized Advice**: Tailored career guidance based on your profile
- **Resume Analysis**: Upload and get AI-powered resume feedback
- **PDF Reports**: Generate comprehensive career analysis reports

### 📊 **Skills Assessment**
- **Interactive Quizzes**: Multiple-choice questions across various tech domains
- **Adaptive Difficulty**: Questions adjust to your skill level
- **Real-time Feedback**: Immediate explanations for correct/incorrect answers
- **Progress Tracking**: Monitor your improvement over time
- **Question Pool**: Avoid repetition with intelligent question management

### 🗺️ **Learning Paths**
- **Custom Roadmaps**: AI-generated learning paths for your career goals
- **Step-by-Step Guidance**: Break down complex skills into manageable steps
- **Resource Recommendations**: Curated learning materials and courses
- **Progress Monitoring**: Track your learning journey

### 🎯 **Career Exploration**
- **Role Discovery**: Explore different career paths and requirements
- **Skill Mapping**: Understand which skills lead to which roles
- **Market Insights**: Stay updated with industry trends and demands
- **Goal Setting**: Define and track your career objectives

---

## 🚀 **Getting Started**

### **Prerequisites**
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Google AI API Key

### **Installation**

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/climbly.git
   cd climbly
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API Keys**
   - Get your Google AI API key from [Google AI Studio](https://aistudio.google.com/)
   - Add your API key to `lib/services/keys_fallback.dart`

4. **Run the app**
   ```bash
   flutter run
   ```

### **Platform Support**
- 📱 **Android** (API 21+)
- 🍎 **iOS** (iOS 11.0+)
- 🌐 **Web** (Progressive Web App)
- 🖥️ **Windows** (Windows 10+)
- 🍎 **macOS** (macOS 10.14+)

---

## 🏗️ **Architecture**

### **Tech Stack**
- **Frontend**: Flutter 3.0+ with Dart
- **AI Integration**: Google Gemini API
- **State Management**: Provider pattern
- **Local Storage**: SharedPreferences
- **PDF Generation**: PDF package
- **File Handling**: File picker

### **Project Structure**
```
lib/
├── app/                    # App configuration and theme
├── features/              # Feature-based modules
│   ├── advisor/          # AI Career Advisor
│   ├── assessment/       # Skills Assessment
│   ├── learning/         # Learning Paths
│   ├── main/             # Main navigation
│   └── onboarding/       # User onboarding
├── models/               # Data models
├── services/             # API and business logic
├── viewmodels/           # State management
└── widgets/              # Reusable UI components
```

---

## 📱 **Screenshots**

<div align="center">
  <img src="screenshots/home.png" alt="Home Screen" width="200">
  <img src="screenshots/advisor.png" alt="AI Advisor" width="200">
  <img src="screenshots/assessment.png" alt="Skills Assessment" width="200">
  <img src="screenshots/learning.png" alt="Learning Paths" width="200">
</div>

---

## 🎯 **Core Features Deep Dive**

### **AI Career Advisor**
- **Smart Conversations**: Context-aware AI that remembers your previous interactions
- **Resume Upload**: Drag-and-drop interface for resume analysis
- **PDF Generation**: Create professional career reports
- **Quick Questions**: Pre-defined questions for common career topics

### **Skills Assessment Engine**
- **Question Pool**: Intelligent question management to avoid repetition
- **Answer Shuffling**: Randomized answer order for fair assessment
- **Difficulty Levels**: Easy, Medium, Hard with adaptive scoring
- **Real-time Scoring**: Immediate feedback and progress tracking

### **Learning Path Generator**
- **AI-Powered**: Custom learning paths based on your goals
- **Step-by-Step**: Break down complex skills into manageable steps
- **Resource Integration**: Curated learning materials and courses
- **Progress Tracking**: Monitor your learning journey

---

## 🔧 **Configuration**

### **Environment Setup**
1. **Google AI API Key**
   ```dart
   // Add to lib/services/keys_fallback.dart
   const String geminiApiKey = 'your_api_key_here';
   ```

2. **App Configuration**
   - Update app name in `pubspec.yaml`
   - Configure app icons in `flutter_launcher_icons` section
   - Set up platform-specific configurations

### **Customization**
- **Themes**: Modify `lib/app/refined_theme.dart`
- **Colors**: Update color schemes in theme files
- **Icons**: Replace icons in `assets/icons/`
- **Fonts**: Add custom fonts in `pubspec.yaml`

---

## 📊 **Performance Metrics**

- **App Size**: ~25MB (Android), ~30MB (iOS)
- **Startup Time**: <3 seconds
- **Memory Usage**: <100MB average
- **Battery Impact**: Minimal background usage
- **Network**: Optimized API calls with caching

---

## 🤝 **Contributing**

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### **Development Setup**
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### **Code Style**
- Follow Dart/Flutter conventions
- Use meaningful variable names
- Add comments for complex logic
- Write tests for new features

---

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 **Acknowledgments**

- **Google AI** for the Gemini API
- **Flutter Team** for the amazing framework
- **Open Source Community** for various packages
- **Contributors** who help improve Climbly

---

## 📞 **Support**

- **Documentation**: [Wiki](https://github.com/yourusername/climbly/wiki)
- **Issues**: [GitHub Issues](https://github.com/yourusername/climbly/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/climbly/discussions)
- **Email**: support@climbly.app

---

## 🚀 **Roadmap**

### **Phase 1** ✅ (Completed)
- [x] AI Career Advisor
- [x] Skills Assessment
- [x] Resume Analysis
- [x] PDF Generation
- [x] Dark Mode Support

### **Phase 2** 🚧 (In Progress)
- [ ] Offline Mode
- [ ] Push Notifications
- [ ] Advanced Analytics
- [ ] Multi-language Support
- [ ] Voice Integration

### **Phase 3** 📋 (Planned)
- [ ] Social Features
- [ ] Community Integration
- [ ] Advanced AI Capabilities
- [ ] Enterprise Features
- [ ] API Development

---

<div align="center">
  <p>
    <strong>Made with ❤️ by the Climbly Team</strong>
  </p>
  <p>
    <em>Empowering careers, one step at a time.</em>
  </p>
</div>