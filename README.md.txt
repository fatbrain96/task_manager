# 📋 Task Manager - Flodo AI Take-Home Assignment

> **Track B: The Mobile Specialist** - A sophisticated Flutter task management application showcasing advanced mobile development patterns, offline-first architecture, and modern UI/UX design.

## 🎥 Demo Video

**[📺 Watch the Live Demo on Loom](https://drive.google.com/file/d/1-afYgPlNu_4JNKhSapAadtEuDiSiQaMQ/view?usp=sharing)**

*Click above to see the app in action - featuring drag-and-drop reordering, blocked task logic, and smooth Material 3 animations.*

---

## 🚀 Project Overview

This Task Manager application demonstrates enterprise-level Flutter development with a focus on **offline-first architecture**, **relational data modeling**, and **advanced state management**. Built as a comprehensive showcase of mobile development expertise, it implements complex business logic while maintaining exceptional user experience.

### 🎯 Key Highlights

- **🔗 Relational Database Logic**: Tasks can be blocked by other tasks with visual feedback
- **⏱️ Network Simulation**: Realistic 2-second delays with loading states and double-tap prevention
- **💾 Offline-First**: Complete functionality without internet connectivity
- **🎨 Modern Material 3 UI**: Beautiful, accessible design following Google's latest guidelines
- **🔄 Persistent Drag-and-Drop**: Custom task ordering saved to local database

---

## ✨ Features Checklist

### Core Requirements ✅
- [x] **📱 Flutter Framework** - Cross-platform mobile application
- [x] **🏗️ Riverpod State Management** - Predictable, testable state architecture
- [x] **🗄️ Isar Local Database** - Fast, relational NoSQL storage
- [x] **🔐 Task Dependencies** - "Blocked by" relationships with visual indicators
- [x] **⏳ Network Delay Simulation** - 2-second delays on create/update operations
- [x] **💿 Local Draft Caching** - Form state persistence with SharedPreferences
- [x] **🎨 Material 3 Design** - Modern UI components and theming

### Advanced Features 🌟
- [x] **🔄 Drag-and-Drop Reordering** - Persistent custom task ordering
- [x] **✏️ Tap-to-Edit Tasks** - Seamless editing with pre-filled forms and draft preservation
- [x] **🗑️ Swipe-to-Delete** - Intuitive task deletion with confirmation dialog
- [x] **  Real-time Search & Filtering** - Instant task discovery
- [x] **🎯 Smart Visual Feedback** - Blocked tasks are greyed out and non-interactive
- [x] **📅 Date Management** - Intuitive date picker with overdue indicators
- [x] **🔄 Pull-to-Refresh** - Smooth data synchronization
- [x] **⚡ Optimistic Updates** - Immediate UI feedback with error recovery

### UI/UX Excellence 🎨
- [x] **🎪 Loading States** - Skeleton screens and progress indicators
- [x] **❌ Error Handling** - Graceful error states with retry mechanisms
- [x] **📱 Responsive Design** - Optimized for various screen sizes
- [x] **♿ Accessibility** - Screen reader support and proper contrast ratios
- [x] **🌈 Consistent Theming** - Cohesive Material 3 color system

---

## 🛠️ Tech Stack & Architecture Decisions

### **Flutter Framework**
- **Why**: Cross-platform development with native performance
- **Benefits**: Single codebase, hot reload, extensive widget library

### **Riverpod for State Management**
- **Why**: Compile-time safety, excellent testing support, provider composition
- **Benefits**: Predictable state updates, automatic dependency injection, memory leak prevention

### **Isar Database v3**
- **Why**: Fast NoSQL database with relational capabilities, no native dependencies
- **Benefits**: Lightning-fast queries, automatic indexing, built-in relationships, offline-first

### **Material 3 Design System**
- **Why**: Google's latest design language with dynamic theming
- **Benefits**: Modern aesthetics, accessibility built-in, consistent user experience

### **SharedPreferences for Caching**
- **Why**: Simple key-value storage for lightweight data persistence
- **Benefits**: Fast access, automatic platform integration, perfect for drafts

---

## 🤖 AI Usage Report
I utilized AI (Gemini) as a pair-programming partner to accelerate boilerplate generation for Riverpod providers and Isar schemas. However, relying on AI required strict code review and debugging. 

**Helpful Prompts:**
* Generating the initial Riverpod `NotifierProvider` logic to handle the `Future.delayed` loading states without freezing the main UI thread.
* Structuring the Isar database queries to sort by a custom integer field for the Drag-and-Drop stretch goal.

**Hallucinations & Engineering Fixes:**
1. **The Async Gap Crash:** When implementing the Swipe-to-Delete Undo feature, the AI generated a `SnackBar` call *after* the `await deleteTask()` operation. Because the task widget was dismissed, its `context` was destroyed, throwing a "deactivated widget's ancestor" error when it tried to read `Theme.of(context)`. I fixed this by capturing both the `ScaffoldMessenger` and the `Theme` into local variables *before* the async gap to ensure safe execution.
2. **Dropdown Memory Assertion Error:** The AI generated a Dropdown selector for the "Blocked By" feature that crashed when editing tasks because it tried to match the exact memory instance of the task rather than its ID. I refactored the Dropdown's `value` logic to safely map the `Task ID` to the fresh database list, preventing assertion errors.

## 🏗️ Project Structure

```
lib/
├── models/                 # Data models and Isar collections
│   ├── task.dart          # Task entity with relationships
│   └── task_status.dart   # Status enumeration
├── repositories/          # Data access layer
│   └── task_repository.dart # CRUD operations and business logic
├── providers/             # Riverpod state management
│   └── task_providers.dart # State notifiers and derived providers
├── screens/               # UI screens
│   ├── task_list_screen.dart    # Main task listing with drag-and-drop
│   └── create_task_screen.dart  # Task creation with draft persistence
├── widgets/               # Reusable UI components
│   └── task_card.dart     # Task display with blocked state logic
├── exceptions/            # Custom error handling
│   └── task_dependency_exception.dart
└── main.dart             # App entry point and configuration
```

---

## 🚦 Getting Started

### Prerequisites

- **Flutter SDK**: `>=3.11.1`
- **Dart SDK**: `>=3.11.0`
- **IDE**: VS Code, Android Studio, or IntelliJ IDEA
- **Devices**: iOS Simulator, Android Emulator, or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/task-manager-flodo.git
   cd task-manager-flodo
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Isar database schemas**
   ```bash
   dart run build_runner build
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

### 🔧 Development Commands

```bash
# Generate code (after model changes)
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Analyze code quality
flutter analyze

# Check for outdated dependencies
flutter pub outdated
```

---

## 📱 Key Features Deep Dive

### 🔗 Relational "Blocked By" Logic
Tasks can be blocked by other tasks, creating a dependency chain. When a task is blocked by an incomplete task:
- **Visual Feedback**: Card becomes semi-transparent (50% opacity)
- **Interaction**: Touch events are disabled with `IgnorePointer`
- **Clear Indicators**: "BLOCKED" badge and blocking task information displayed

### ⏱️ Network Delay Simulation
All create/update operations include a mandatory 2-second delay to simulate real-world network conditions:
- **Loading States**: Buttons show `CircularProgressIndicator`
- **Double-tap Prevention**: Buttons become non-interactive during operations
- **User Feedback**: Clear visual indication of ongoing operations

### 💾 Draft Persistence
Form data is automatically saved to prevent data loss:
- **Auto-save**: Text changes trigger immediate SharedPreferences storage
- **Auto-restore**: Drafts loaded on screen initialization
- **Smart Cleanup**: Drafts cleared after successful task creation

### 🔄 Drag-and-Drop Reordering
Custom task ordering with database persistence:
- **Smooth Animations**: Flutter's `ReorderableListView` with optimistic updates
- **Database Sync**: Sort order saved to Isar with batch operations
- **Error Recovery**: Failed operations revert UI state with user notification

### ✏️ Tap-to-Edit Functionality
Seamless task editing with intelligent form handling:
- **Tap Navigation**: Tap any task card to open edit mode
- **Pre-filled Forms**: All fields automatically populated with existing data
- **Draft Intelligence**: Drafts disabled during editing to preserve original data
- **Dual Mode UI**: Dynamic titles and button text based on create/edit mode
- **Consistent UX**: Same 2-second delay and loading states for both operations
- **Smart Updates**: Preserves task relationships and sort order during edits

### 🗑️ Swipe-to-Delete with Undo
Intuitive task deletion with safety measures:
- **Swipe Gesture**: Natural right-to-left swipe reveals delete action
- **Visual Feedback**: Red background with delete icon and label
- **Instant Deletion**: No confirmation dialog for smooth UX
- **Undo Functionality**: SnackBar with "UNDO" action to restore deleted tasks
- **Dependency Protection**: TaskDependencyException prevents deletion of blocking tasks
- **Smart Recovery**: Undo preserves all task properties and relationships

---

## 🎨 Design Philosophy

This application follows **Material 3 Design** principles with emphasis on:

- **Accessibility First**: Proper contrast ratios, screen reader support, touch targets
- **Consistent Theming**: Dynamic color system with semantic color tokens
- **Smooth Animations**: 60fps animations with proper easing curves
- **Information Hierarchy**: Clear visual hierarchy with appropriate typography scales
- **Error Prevention**: Validation, confirmation dialogs, and clear error states

---

## 🧪 Testing Strategy

The application is built with testability in mind:

- **Unit Tests**: Repository logic, business rules, and data transformations
- **Widget Tests**: UI components, user interactions, and state changes
- **Integration Tests**: End-to-end user flows and database operations
- **Provider Tests**: State management logic and side effects

---

## 📈 Performance Optimizations

- **Lazy Loading**: Tasks loaded on-demand with pagination support
- **Efficient Rebuilds**: Riverpod's fine-grained reactivity prevents unnecessary rebuilds
- **Database Indexing**: Isar automatically indexes frequently queried fields
- **Memory Management**: Proper disposal of controllers and subscriptions
- **Asset Optimization**: Compressed images and efficient icon usage

---

## 🔮 Future Enhancements

- **🔄 Cloud Synchronization**: Firebase/Supabase integration for multi-device sync
- **📊 Analytics Dashboard**: Task completion metrics and productivity insights
- **🔔 Push Notifications**: Deadline reminders and task updates
- **👥 Team Collaboration**: Shared tasks and real-time collaboration
- **🎯 Smart Suggestions**: AI-powered task prioritization and scheduling

---

## 📄 License

This project is created as part of the Flodo AI take-home assignment and is intended for evaluation purposes.

---

## 👨‍💻 Developer

PARAKH KUMAR SRIVASTAV
- 📧 Email: srivastavparakhkumar@gmail.com
- 💼 LinkedIn: https://linkedin.com/in/parakh7787
- 🐙 GitHub: https://github.com/fatbrain96

---

*Built with ❤️ using Flutter and modern mobile development best practices.*