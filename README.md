# College Management System

A Flutter-based College Management System mobile application designed to provide separate role-based experiences for Teachers, Students, and Parents.

The application provides a structured platform for managing assignments, submissions, grades, announcements, notifications, and student academic progress.

## Features

### Teacher

- Teacher login and dashboard
- View assignment statistics
- Create and manage assignments
- View student assignments and submissions
- Grade assignments
- Publish class announcements
- View recent classroom activity
- Assignment submission analytics

### Student

- Student login and dashboard
- View assigned coursework
- Track assignment deadlines
- View assignment details
- Upload completed assignments
- View grades
- View notifications
- Track submission history

### Parent

- Parent login and dashboard
- Monitor student academic progress
- View grades and performance
- View attendance information
- View pending and submitted assignments
- View student activity timeline
- Monitor teacher remarks and academic updates

## UI/UX

The application follows a modern Material 3 design approach with:

- Role-specific dashboards
- Responsive layouts
- Modern cards and statistics
- Progress indicators
- Assignment status indicators
- Activity timelines
- Charts for academic/assignment insights
- Loading and empty states
- Confirmation dialogs
- Snackbars and user feedback
- Consistent typography, spacing and components

## Technology Stack

- **Flutter**
- **Dart**
- **Material 3**
- **Provider**
- **MVVM Architecture**
- **Firebase / Firebase-ready service architecture**
- **Cloud Firestore**
- **Firebase Authentication**
- **Firebase Storage**
- **Firebase Cloud Messaging**
- **FlutterFire**
- **File Picker**

## Architecture

The project follows an MVVM-oriented structure to separate UI, presentation logic, data models and services.

```text
lib/
├── config/
│   ├── app.dart
│   ├── routes.dart
│   └── theme.dart
│
├── models/
│   ├── activity_model.dart
│   ├── announcement_model.dart
│   ├── assignment_model.dart
│   ├── attendance_model.dart
│   ├── grade_model.dart
│   ├── notification_model.dart
│   ├── submission_model.dart
│   └── user_model.dart
│
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── notification_service.dart
│   ├── parent_service.dart
│   ├── storage_service.dart
│   ├── student_service.dart
│   └── teacher_service.dart
│
├── viewmodels/
│   ├── auth_viewmodel.dart
│   ├── parent_viewmodel.dart
│   ├── student_viewmodel.dart
│   └── teacher_viewmodel.dart
│
├── views/
│   ├── auth/
│   ├── parent/
│   ├── splash/
│   ├── student/
│   └── teacher/
│
├── widgets/
│   └── reusable UI components
│
└── main.dart
```

## Role-Based Navigation

The application provides separate navigation flows for:

```text
Teacher
   ↓
Teacher Dashboard
   ├── Create Assignment
   ├── View Assignments
   ├── Submissions
   ├── Grade Assignment
   └── Publish Announcement

Student
   ↓
Student Dashboard
   ├── Assignments
   ├── Assignment Details
   ├── Upload Assignment
   ├── Grades
   └── Notifications

Parent
   ↓
Parent Dashboard
   ├── Student Progress
   ├── Grades
   └── Activity Timeline
```

## Getting Started

### Prerequisites

Make sure the following are installed:

- Flutter SDK
- Dart SDK
- Android Studio
- Android SDK
- Git

Verify Flutter installation:

```bash
flutter doctor
```

### Installation

Clone the repository:

```bash
git clone https://github.com/Ahmed-Afzall/college_management_system.git
```

Navigate to the project:

```bash
cd college_management_system
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Testing

The project includes unit, widget and workflow-oriented tests.

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

The final submission was validated with:

```text
flutter analyze
No issues found.

flutter test
14 tests passed.
```

## Building the APK

Generate a release APK using:

```bash
flutter build apk --release
```

The generated APK will be located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Demo Authentication

The current demonstration build uses predefined demo authentication credentials for showcasing the different role-based workflows.

### Teacher

```text
Email: teacher@college.com
Password: password123
```

### Student

```text
Email: student@college.com
Password: password123
```

### Parent

```text
Email: parent@college.com
Password: password123
```

## Current Implementation

The current version focuses on delivering:

- Complete role-based application structure
- Teacher, Student and Parent dashboards
- Assignment management interfaces
- Submission and grading interfaces
- Academic progress views
- Notifications
- Charts and dashboard analytics
- MVVM-based project structure
- Reusable UI components
- Validation and error handling
- Automated tests
- Release APK

## Future Enhancements

The following improvements can be implemented in the next iteration to move the application from a demonstration build toward a fully production-ready system:

### Real-Time Assignment Workflow

Connect the complete workflow:

```text
Teacher creates assignment
        ↓
Assignment stored in Firestore
        ↓
Student receives assignment
        ↓
Student submits work
        ↓
Teacher receives submission
        ↓
Teacher grades submission
        ↓
Student and Parent see updated grade
```

### Backend Integration

- Complete Firestore integration
- Real-time data synchronization
- Firebase Storage for assignment files
- Persistent user profiles
- Production authentication

### Notifications

Implement end-to-end Firebase Cloud Messaging for:

- New assignments
- Submission confirmations
- Graded assignments
- New announcements
- Academic updates

### Security

- Firebase Authentication
- Firestore Security Rules
- Role-based authorization
- Secure file access
- Protected teacher, student and parent data

### Additional Improvements

- Offline support and local caching
- Attendance management
- Advanced academic analytics
- Search and filtering
- Calendar integration
- Expanded automated test coverage
- Accessibility improvements

## Project Status

**Status: Functional Demonstration / Internship Technical Project**

The current release prioritizes a stable role-based mobile application, complete UI workflows, project architecture, automated testing and APK delivery. The remaining production-level backend synchronization and security enhancements are documented above as future development areas.

## Author

**Ahmed Afzal**

MSc Data Science  
Flutter | Data Analytics | AI/ML

## License

This project was developed as a technical project for evaluation purposes.
