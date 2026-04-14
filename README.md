# Nurse App

A Flutter application designed for nurses to manage patient records, track vitals, and handle patient registration efficiently.

## Features

- Secure login system for nurses
- Patient registration with comprehensive details
- Patient search by name or phone number
- Patient history tracking
- Vitals and diagnosis management
- Doctor's schedule viewing
- Prescription tracking
- Visit history management

## Getting Started

### Prerequisites

- Flutter SDK (latest version)
- Android Studio / VS Code
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/nurse-app.git
```

2. Navigate to the project directory:
```bash
cd nurse-app
```

3. Install dependencies:
```bash
flutter pub get
```

4. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── models/
│   └── patient.dart
├── providers/
│   └── patient_provider.dart
├── screens/
│   ├── login_screen.dart
│   ├── patient_registration_screen.dart
│   ├── patient_list_screen.dart
│   └── patient_details_screen.dart
└── main.dart
```

## Usage

1. Login with nurse credentials
2. Register new patients or view existing ones
3. Update patient information and vitals
4. Track patient visits and prescriptions
5. View doctor's schedule for the day

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details. 