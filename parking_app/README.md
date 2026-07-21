# 📱 ParkIt User App

The **ParkIt User App** is the customer-facing mobile application of the **ParkIt Smart Parking Management System**, developed using **Flutter**. It allows users to discover nearby parking locations, reserve parking spaces, make secure online payments, manage vehicles, and view their booking history through a modern and user-friendly interface.

The application communicates with the ParkIt Spring Boot backend using REST APIs and uses **Firebase Phone Authentication** for secure user login.

---

## ✨ Features

- Secure phone number authentication using Firebase
- Search and explore nearby parking locations
- View parking availability in real time
- Book hourly or multi-day parking
- Secure online payments using Razorpay
- Manage registered vehicles
- View active bookings and booking history
- Receive parking notifications using Firebase Cloud Messaging (FCM)
- Automatic JWT token refresh for seamless login sessions
- Modern Material Design user interface

---

## 🛠 Technology Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter |
| Language | Dart |
| Backend | Spring Boot REST API |
| Database | PostgreSQL |
| Authentication | Firebase Phone Authentication |
| Payments | Razorpay |
| Notifications | Firebase Cloud Messaging (FCM) |
| Maps | Google Maps Flutter |
| Local Storage | Shared Preferences |
| Secure Storage | Flutter Secure Storage |

---

## 📋 Prerequisites

Before running the application, install the following software:

- Flutter SDK (Latest Stable Version)
- Dart SDK
- Android Studio
- Android SDK
- Java 17 or later
- Git

Verify your Flutter installation:

```bash
flutter doctor
```

Resolve any issues reported by Flutter before continuing.

---

## 📂 Project Structure

```text
parking_app/
│
├── android/          # Android-specific configuration
├── assets/           # Images and application assets
├── ios/              # iOS configuration
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
├── web/
├── windows/
├── pubspec.yaml
└── README.md
```

---

## 📦 Main Dependencies

The application uses the following major Flutter packages:

| Package | Purpose |
|---------|---------|
| firebase_auth | Phone Authentication |
| firebase_core | Firebase initialization |
| firebase_messaging | Push Notifications |
| razorpay_flutter | Online Payments |
| google_maps_flutter | Maps |
| geolocator | User Location |
| geocoding | Address Conversion |
| http | REST API Communication |
| flutter_secure_storage | Secure JWT Storage |
| shared_preferences | Local Storage |
| google_fonts | Custom Fonts |

---

## 📸 Screens Included

The application contains the following primary screens:

- Login
- Home
- Parking Details
- Booking
- Payment
- My Bookings
- Booking History
- Vehicle Management
- Notifications
- User Profile



---

# 🚀 Installation & Setup

Follow the steps below to run the ParkIt User App on your local machine.

## 1. Clone the Repository

```bash
git clone https://github.com/SalmanSalman-786/parkit-v2.git

cd parkit-v2/parking_app
```

---

## 2. Install Dependencies

Run the following command to download all required Flutter packages.

```bash
flutter pub get
```

Verify that no dependency errors are reported.

---

## 3. Firebase Setup

The application uses **Firebase Phone Authentication** and **Firebase Cloud Messaging (FCM)**.

The `google-services.json` file is **not included** in this repository.

Each developer must create their own Firebase project.

### Steps

1. Go to the Firebase Console.
2. Create a new Firebase project.
3. Register an Android application.
4. Download the `google-services.json` file.
5. Copy the file into:

```text
parking_app/
└── android/
    └── app/
        └── google-services.json
```

---

### Enable Firebase Services

Enable the following services in your Firebase project:

- Phone Authentication
- Firebase Cloud Messaging (FCM)

For testing Phone Authentication, Firebase Test Phone Numbers can be used during development.

---

## 4. Configure the Backend Server

The application communicates with the Spring Boot backend through the `serverUrl` variable.

Open the following file:

```text
lib/services/api_service.dart
```

Locate:

```dart
static const String serverUrl =
    "https://parkit-v1-production.up.railway.app";
```

### Using the deployed backend

No changes are required.

### Using a local backend

Replace the production URL with your local server.

Android Emulator:

```dart
static const String serverUrl = "http://10.0.2.2:8080";
```

Physical Android Device:

```dart
static const String serverUrl = "http://YOUR_LOCAL_IP:8080";
```

Replace `YOUR_LOCAL_IP` with the IP address of the computer running the backend.

---

## 5. Verify Flutter Installation

Run:

```bash
flutter doctor
```

Ensure all required components are installed before continuing.

---

## 6. Run the Application

Connect an Android device or start an Android emulator.

Then run:

```bash
flutter run
```

Flutter will build and install the application on the selected device.

---

## 7. Build Release APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available in:

```text
build/app/outputs/flutter-apk/
```


---

# 📱 Using the Application

After successfully running the application, you can use the following features.

## User Authentication

The application uses **Firebase Phone Authentication** for secure login.

1. Enter your phone number.
2. Verify the OTP sent by Firebase.
3. After successful verification, the backend authenticates the user.
4. JWT Access and Refresh Tokens are securely stored for future sessions.

---

## Booking Flow

The typical booking process is:

1. Login to the application.
2. Browse or search for a parking location.
3. View parking details and availability.
4. Select the vehicle type.
5. Choose the booking duration.
6. Review the booking summary.
7. Complete payment using Razorpay.
8. Receive booking confirmation.
9. Arrive at the parking location for entry.

---

## Notifications

The application uses **Firebase Cloud Messaging (FCM)** to notify users about important events such as:

- Booking confirmation
- Booking reminders
- Parking updates
- Payment updates
- System announcements

---

# 📂 Important Directories

| Directory | Description |
|-----------|-------------|
| `lib/screens` | Application screens |
| `lib/models` | Data models |
| `lib/services` | API and business logic |
| `lib/widgets` | Reusable UI components |
| `lib/utils` | Utility classes |
| `assets/images` | Application images |
| `android` | Android platform configuration |
| `ios` | iOS platform configuration |

---

# 🖼 Assets

All application images are stored in:

```text
assets/images/
```

If new assets are added, update `pubspec.yaml` and run:

```bash
flutter pub get
```

---

# 🔄 Updating Dependencies

To install packages after modifying `pubspec.yaml`:

```bash
flutter pub get
```

To upgrade packages:

```bash
flutter pub upgrade
```

---

# 🔒 Security Notes

For security reasons, do **not** commit the following files to GitHub:

- `android/app/google-services.json`
- API keys
- Personal Firebase credentials

Each developer should configure their own Firebase project for local development.

---

# 🤝 Development Workflow

A typical development workflow is:

1. Pull the latest changes from the repository.
2. Run `flutter pub get`.
3. Ensure the backend server is running.
4. Start the Flutter application.
5. Test your changes.
6. Commit and push your updates.

Keeping dependencies updated and syncing with the latest backend changes helps avoid compatibility issues.


---

# 🔧 Troubleshooting

Below are some common issues you may encounter while setting up or running the application.

## Flutter SDK Not Found

Verify that Flutter is installed correctly.

```bash
flutter doctor
```

If Flutter is not recognized, ensure it has been added to your system's PATH.

---

## Missing `google-services.json`

If you receive an error related to Firebase configuration, make sure the `google-services.json` file has been placed in:

```text
android/app/google-services.json
```

The file must be downloaded from your own Firebase project.

---

## Unable to Connect to Backend

If the application cannot communicate with the backend:

- Ensure the backend server is running.
- Verify the `serverUrl` in `lib/services/api_service.dart`.
- If using a physical Android device, use your computer's local IP address instead of `localhost`.

---

## Dependency Errors

If package-related errors occur, run:

```bash
flutter clean

flutter pub get
```

Then rebuild the application.

---

## Build Failures

If Android build issues occur, try:

```bash
flutter clean

flutter pub get

flutter run
```

Also ensure:

- Android SDK is installed.
- Java 17 or later is available.
- Flutter Doctor reports no critical issues.

---

# ✅ Expected Result

After completing the setup successfully, you should be able to:

- Launch the application.
- Sign in using Firebase Phone Authentication.
- Browse available parking locations.
- Create parking bookings.
- Make payments using Razorpay Test Mode.
- Manage vehicles.
- View booking history.
- Receive push notifications from Firebase.

---

# ☑️ Setup Checklist

Before running the application, verify the following:

- Flutter SDK installed
- Android Studio installed
- Android SDK configured
- Firebase project created
- `google-services.json` added
- Phone Authentication enabled
- Firebase Cloud Messaging enabled
- Backend server running or production URL configured
- Dependencies installed using `flutter pub get`

---

# 🤝 Contributing

If you would like to contribute to this project:

1. Fork the repository.
2. Create a new feature branch.
3. Commit your changes.
4. Push the branch.
5. Open a Pull Request describing your changes.

Please ensure your code follows the existing project structure and coding style.

---



For backend setup instructions, refer to the `backend-postgreSQL/README.md` included in this repository.