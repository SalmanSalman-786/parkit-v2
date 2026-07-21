# 🛡️ ParkIt Guard App

The **ParkIt Guard App** is the mobile application designed for parking attendants and security personnel in the **ParkIt Smart Parking Management System**. It enables guards to manage vehicle entry and exit, verify bookings, process walk-in parking, monitor parking activity, and handle exit payments efficiently.

The application communicates securely with the ParkIt Spring Boot backend using REST APIs and JWT-based authentication.

---

## ✨ Features

- Guard Login using Username and Password
- Secure JWT Authentication with Automatic Token Refresh
- QR Code Scanner for Booking Verification
- Vehicle Number Lookup
- Vehicle Entry and Exit Management
- Walk-in Vehicle Registration
- Exit Payment Processing
- Fine Payment Processing
- QR Code Payment Support
- Parking Capacity Monitoring
- Revenue Dashboard
- Today's Activity Monitoring
- Real-time Updates using WebSockets
- OCR-based Vehicle Number Recognition
- Modern Flutter Material UI

---

## 🛠 Technology Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter |
| Language | Dart |
| Backend | Spring Boot REST API |
| Database | PostgreSQL |
| Authentication | JWT Authentication |
| Payments | Razorpay |
| QR Scanning | Mobile Scanner |
| OCR | Google ML Kit Text Recognition |
| Camera | Flutter Camera |
| Real-time Communication | STOMP WebSocket |
| Local Storage | Shared Preferences |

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

Resolve any reported issues before proceeding.

---

## 📂 Project Structure

```text
guard_app/
│
├── android/          # Android configuration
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
| http | REST API Communication |
| shared_preferences | Local Storage |
| mobile_scanner | QR Code Scanner |
| camera | Camera Access |
| google_mlkit_text_recognition | OCR |
| image | Image Processing |
| qr_flutter | QR Code Generation |
| stomp_dart_client | WebSocket Communication |
| razorpay_flutter | Payment Processing |
| intl | Date & Time Formatting |

---

## 👨‍💼 Main Functionalities

The Guard App provides the following operational features:

- Guard Authentication
- Parking Selection
- Vehicle Entry
- Vehicle Exit
- Walk-in Vehicle Registration
- Booking Verification
- QR Code Scanning
- Exit Payment Collection
- Fine Collection
- Parking Monitoring Dashboard
- Revenue Monitoring
- Today's Activity
- Capacity Monitoring



---

# 🚀 Installation & Setup

Follow the steps below to set up and run the ParkIt Guard App on your local machine.

## 1. Clone the Repository

```bash
git clone https://github.com/SalmanSalman-786/parkit-v2.git

cd parkit-v2/guard_app
```

---

## 2. Install Dependencies

Download all required Flutter packages.

```bash
flutter pub get
```

Ensure all packages are installed successfully before continuing.

---

## 3. Configure the Backend Server

The Guard App communicates with the same Spring Boot backend used by the ParkIt User App.

Open the following file:

```text
lib/services/api_service.dart
```

Locate the backend URL configuration.

### Using the Production Backend

No changes are required.

### Using a Local Backend

Replace the production URL with your local backend.

For Android Emulator:

```dart
return "http://10.0.2.2:8080/api";
```

For a Physical Android Device:

```dart
return "http://YOUR_LOCAL_IP:8080/api";
```

Replace `YOUR_LOCAL_IP` with the IP address of the computer running the backend.

---

## 4. Verify Flutter Installation

Run:

```bash
flutter doctor
```

Resolve any issues reported by Flutter before proceeding.

---

## 5. Run the Application

Connect an Android device or start an Android emulator.

Run the application using:

```bash
flutter run
```

Flutter will build and install the application on the selected device.

---

## 6. Guard Login

The Guard App uses **guard credentials** created by the administrator.

Use the username and password assigned through the ParkIt Admin Dashboard to log in.

> **Note:** Guard accounts cannot be created directly from the application.

---

## 7. Select Assigned Parking

After logging in for the first time:

1. Select the assigned parking location.
2. The selected parking will be saved locally.
3. All guard operations will be performed for the selected parking area.

---

## 8. Build Release APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available in:

```text
build/app/outputs/flutter-apk/
```

---

## 9. Updating Dependencies

Whenever `pubspec.yaml` is modified, run:

```bash
flutter pub get
```

To upgrade packages:

```bash
flutter pub upgrade
```


---

# 📱 Using the Guard App

After logging in successfully, guards can perform the following operations:

## Vehicle Entry

- Search bookings using the vehicle number or booking ID.
- Verify booking details.
- Mark vehicle entry.
- Update the booking status.

---

## Vehicle Exit

- Search for the vehicle.
- View parking duration and payment details.
- Process exit payment if applicable.
- Mark the vehicle as exited.

---

## Walk-in Parking

The Guard App allows registration of walk-in vehicles without prior booking.

Guards can:

- Register walk-in vehicles.
- Record vehicle information.
- Process payments.
- Complete vehicle entry.

---

## Monitoring Dashboard

The dashboard provides real-time information about the selected parking location, including:

- Current parking capacity
- Active bookings
- Active walk-in vehicles
- Revenue summary
- Upcoming arrivals
- Overstayed vehicles
- Today's activity
- Parking logs

---

## QR Code Support

The Guard App supports QR code scanning for faster booking verification and payment processing.

---

# 📂 Important Directories

| Directory | Description |
|-----------|-------------|
| `lib/screens` | Application screens |
| `lib/models` | Data models |
| `lib/services` | API communication |
| `lib/widgets` | Reusable UI widgets |
| `lib/utils` | Utility classes |
| `android` | Android configuration |
| `ios` | iOS configuration |

---

# 🔒 Security Notes

For security reasons:

- Do not store guard credentials in source code.
- Do not commit API keys or sensitive configuration files.
- Always use HTTPS when connecting to the production backend.
- Keep the application updated with the latest backend changes.

---

# 🔧 Troubleshooting

## Unable to Connect to Backend

If the Guard App cannot communicate with the backend:

- Verify that the backend server is running.
- Check the backend URL in `lib/services/api_service.dart`.
- If using a physical Android device, use your computer's local IP address instead of `localhost`.

---

## Login Failed

If guard login fails:

- Verify the username and password.
- Ensure the guard account exists.
- Confirm the guard has been assigned to a parking location.
- Check that the backend authentication service is running.

---

## QR Scanner Not Working

If QR scanning does not work:

- Grant camera permission.
- Restart the application.
- Ensure the QR code is clear and fully visible.

---

## Build Errors

If build errors occur:

```bash
flutter clean

flutter pub get

flutter run
```

Also verify that:

- Flutter SDK is installed correctly.
- Android SDK is configured.
- Java 17 or later is installed.
- `flutter doctor` reports no critical issues.

---

# ✅ Expected Result

After completing the setup successfully, you should be able to:

- Log in with a guard account.
- Select an assigned parking location.
- Verify bookings.
- Manage vehicle entry and exit.
- Register walk-in vehicles.
- Process exit and fine payments.
- View parking statistics and revenue.
- Monitor parking activity in real time.

---

# ☑️ Setup Checklist

Before running the application, verify the following:

- Flutter SDK installed
- Android Studio installed
- Android SDK configured
- Backend server running or production URL configured
- Guard account created by the administrator
- Dependencies installed using `flutter pub get`

---

For backend setup instructions, refer to the `backend-postgreSQL/README.md` included in this repository.