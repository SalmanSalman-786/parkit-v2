# 🚗 ParkIt Backend

Backend service for **ParkIt**, a Smart Parking Management System built with **Spring Boot**, **PostgreSQL**, and **JWT Authentication**.

The backend provides REST APIs for the User App, Guard App, and Admin Dashboard. It manages user authentication, parking management, bookings, payments, notifications, and real-time communication.

---

# Quick Start

```bash
git clone https://github.com/SalmanSalman-786/parkit-v2.git

cd parkit-v2/backend-postgreSQL

.\mvnw.cmd spring-boot:run
```

**Before running the backend, make sure you have configured:**

- PostgreSQL
- Firebase
- Razorpay
- Cloudinary

Continue reading this guide for the complete setup instructions.

# Features

- JWT Authentication with Access & Refresh Tokens
- Firebase Phone Authentication
- Role-Based Access Control (Admin, User, Guard)
- Parking Management
- Parking Booking System
- Walk-in Vehicle Management
- Razorpay Payment Integration
- Cloudinary Image Upload
- Firebase Cloud Messaging (FCM)
- Real-time Updates using WebSockets
- PostgreSQL Database
- Rate Limiting using Bucket4j
- RESTful API Architecture

---

# Technology Stack

| Category | Technology |
|----------|------------|
| Language | Java 17 |
| Framework | Spring Boot 4.0.6 |
| Build Tool | Maven |
| Database | PostgreSQL |
| ORM | Spring Data JPA |
| Security | Spring Security + JWT |
| Authentication | Firebase Phone Authentication |
| Payments | Razorpay |
| Image Storage | Cloudinary |
| Notifications | Firebase Cloud Messaging (FCM) |
| Real-time Communication | WebSockets |
| Rate Limiting | Bucket4j |

---

# Project Structure

```text
backend-postgreSQL
│
├── .mvn/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com.parking.backend
│   │   │       ├── config/
│   │   │       ├── controller/
│   │   │       ├── dto/
│   │   │       ├── exception/
│   │   │       ├── mapper/
│   │   │       ├── model/
│   │   │       ├── repository/
│   │   │       ├── security/
│   │   │       ├── service/
│   │   │       ├── util/
│   │   │       └── BackendApplication.java
│   │   │
│   │   └── resources/
│   │       ├── application.properties
│   │       └── ...
│   │
│   └── test/
│
├── uploads/
├── pom.xml
├── mvnw
├── mvnw.cmd
└── README.md
```

---

# Repository Structure

```text
parkit-v2
│
├── backend-postgreSQL
├── parking_app
├── guard_app
└── admin-dashboard
```

# System Architecture

```
                Flutter User App
                       │
                       │
                Flutter Guard App
                       │
                       │
              React Admin Dashboard
                       │
                       ▼
              Spring Boot Backend
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
   PostgreSQL      Firebase      Razorpay
                        │
                        ▼
                   Cloudinary
```

---

# Supported Modules

- Authentication
- User Management
- Guard Management
- Parking Management
- Booking Management
- Walk-in Management
- Payment Processing
- Image Upload
- Notifications
- Real-time Updates
- Dashboard APIs


# Required Accounts

Before running the backend, create the following accounts:

- PostgreSQL
- Firebase
- Razorpay (Test Mode)
- Cloudinary

These services are required for local development.

# Prerequisites

Before running the backend, make sure the following software is installed on your system.

| Software | Recommended Version |
|----------|---------------------|
| Java JDK | 17 LTS or later |
| Git | Latest |
| PostgreSQL | 17 or later |
| IDE | IntelliJ IDEA or VS Code |
| API Testing | Postman (Optional) |

---

# Clone the Repository

Clone the project from GitHub.

```bash
git clone https://github.com/SalmanSalman-786/parkit-v2.git
```

Navigate to the backend folder.

```bash
cd parkit-v2/backend-postgreSQL
```

---

# Install Java

Verify that Java is installed.

```bash
java -version
```

Expected output should show Java 17 or later.

Example:

```text
openjdk version "17.x.x"
```

Also verify the Java compiler.

```bash
javac -version
```

---

# Install PostgreSQL

1. Download PostgreSQL from the official website.
2. Install PostgreSQL.
3. Remember the password you set for the `postgres` user.
4. Open pgAdmin after installation.

---

# Create Database

Create a database named:

```text
parkit
```

You can either use pgAdmin or run:

```sql
CREATE DATABASE parkit;
```

No tables need to be created manually. The backend will create the required tables automatically when it starts.

---

# Configure PostgreSQL Connection

Open:

```text
src/main/resources/application.properties
```

Update the database configuration.

Example:

```properties
DB_URL=jdbc:postgresql://localhost:5432/parkit
DB_USERNAME=postgres
DB_PASSWORD=your_password
```

Replace:

- `your_password` → Your PostgreSQL password

---

# Maven Wrapper

This project includes the Maven Wrapper.

You do **not** need to install Maven separately.

Run the project using:

### Windows

```bash
.\mvnw.cmd spring-boot:run
```

### Linux / macOS

```bash
./mvnw spring-boot:run
```

If Maven is already installed globally, you can also use:

```bash
mvn spring-boot:run
```

---

# Verify Installation

Check the installed Java version.

```bash
java -version
```

Check Git.

```bash
git --version
```

Verify PostgreSQL is running by opening pgAdmin and confirming the server status is **Running**.

---

# IDE Setup

The project can be opened in:

- IntelliJ IDEA (Recommended)
- Visual Studio Code

If using VS Code, install the following extensions:

- Extension Pack for Java
- Spring Boot Extension Pack
- Lombok Annotations Support
- PostgreSQL

---

# Project Dependencies

The first build downloads all required dependencies automatically.

To download dependencies without running the project:

Windows

```bash
.\mvnw.cmd clean install
```

Linux/macOS

```bash
./mvnw clean install
```

This may take several minutes depending on your internet connection.

# Backend Configuration

Before starting the backend, configure all required environment variables and external services.

---

# Environment Variables

Open:

```text
src/main/resources/application.properties
```

Update the following values according to your local environment.

## Database

```properties
DB_URL=jdbc:postgresql://localhost:5432/parkit
DB_USERNAME=postgres
DB_PASSWORD=your_postgresql_password
```

---

## JWT

Generate a secure random secret and update:

```properties
JWT_SECRET=your_jwt_secret
```

> **Note:** Never commit your actual JWT secret to GitHub.

---

## Admin Registration

```properties
ADMIN_REGISTRATION_KEY=your_admin_registration_key
```

This key is used when registering new administrators.

---

## Firebase

```properties
FIREBASE_SERVICE_ACCOUNT_JSON=path_to_service_account_json
```

The value should point to your Firebase Service Account JSON file.

Example:

```properties
FIREBASE_SERVICE_ACCOUNT_JSON=C:/Users/YourName/firebase/serviceAccountKey.json
```

---

## Razorpay

```properties
RAZORPAY_KEY_ID=rzp_test_xxxxxxxxxxxxx
RAZORPAY_KEY_SECRET=xxxxxxxxxxxxxxxx
RAZORPAY_WEBHOOK_SECRET=xxxxxxxxxxxxxxxx
```

Use your own Razorpay **Test Mode** credentials during development.

---

## Cloudinary

```properties
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

Use your own Cloudinary account.

---

## CORS

Allow requests from your frontend applications.

Example:

```properties
CORS_ALLOWED_ORIGINS=http://localhost:5173,http://localhost:8080
```

Modify this list if your frontend runs on different ports.

---

# Firebase Setup

This project uses **Firebase Authentication** for phone number verification and **Firebase Cloud Messaging (FCM)** for push notifications.

## Step 1

Go to the Firebase Console.

Create a new Firebase project.

---

## Step 2

Enable **Phone Authentication**.

Authentication

→ Sign-in Method

→ Enable **Phone**

---

## Step 3

Generate a Service Account Key.

Project Settings

→ Service Accounts

→ Generate New Private Key

Download the JSON file.

---

## Step 4

Store the JSON file in a secure location on your computer.

Do **not** commit it to Git.

---

## Step 5

Update the following property:

```properties
FIREBASE_SERVICE_ACCOUNT_JSON=path_to_service_account_json
```

---

# Razorpay Setup

1. Create a Razorpay account.
2. Switch to **Test Mode**.
3. Generate:

- Key ID
- Key Secret

Update:

```properties
RAZORPAY_KEY_ID=
RAZORPAY_KEY_SECRET=
```

Generate a Webhook Secret and update:

```properties
RAZORPAY_WEBHOOK_SECRET=
```

---

# Cloudinary Setup

Create a free Cloudinary account.

Copy:

- Cloud Name
- API Key
- API Secret

Update:

```properties
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=
```

---

# Security Notes

Never commit:

- JWT Secret
- Firebase Service Account JSON
- Razorpay Keys
- Cloudinary Credentials
- Database Passwords

These values should remain private and should not be pushed to GitHub.


# Running the Backend

After completing all the configuration steps, you can start the backend.

## Default Server

The backend starts on:

```text
http://localhost:8080
```

## Using Maven Wrapper (Recommended)

### Windows

```bash
.\mvnw.cmd spring-boot:run
```

### Linux / macOS

```bash
./mvnw spring-boot:run
```

---

## Using Installed Maven

If Maven is already installed on your system, you can also run:

```bash
mvn spring-boot:run
```

---

# Successful Startup

If everything is configured correctly, you should see logs similar to:

```text
Started BackendApplication in XX.XXX seconds
```

and

```text
Tomcat started on port 8080
```

The backend is now running at:

```text
http://localhost:8080
```

---

# Verify the Backend

Open your browser and visit:

```text
http://localhost:8080
```

If your application does not have a default endpoint, use Postman or your frontend applications to verify that the APIs are responding correctly.

You can also check that the backend:

- Starts without errors
- Connects successfully to PostgreSQL
- Initializes Firebase
- Creates all required database tables

---

# Running in an IDE

## IntelliJ IDEA

1. Open the `backend-postgreSQL` folder.
2. Wait for Maven to download dependencies.
3. Run `BackendApplication.java`.

## Visual Studio Code

1. Open the project folder.
2. Wait for Java extensions to finish loading.
3. Open `BackendApplication.java`.
4. Click **Run**.

---

# Common Errors

## Database Connection Failed

### Error

```text
Failed to configure a DataSource
```

### Solution

- Ensure PostgreSQL is running.
- Verify `DB_URL`.
- Verify `DB_USERNAME`.
- Verify `DB_PASSWORD`.
- Make sure the `parkit` database exists.

---

## Port 8080 Already in Use

### Error

```text
Port 8080 was already in use
```

### Solution

Stop the application using port **8080**, or change the server port in:

```properties
server.port=8081
```

---

## Firebase Initialization Failed

### Error

```text
FirebaseApp with name DEFAULT doesn't exist
```

or

```text
FileNotFoundException
```

### Solution

- Verify the service account JSON file exists.
- Check the `FIREBASE_SERVICE_ACCOUNT_JSON` path.
- Make sure the JSON file belongs to your Firebase project.

---

## JWT Errors

### Error

```text
JWT signature does not match
```

### Solution

- Verify the `JWT_SECRET`.
- Do not change the JWT secret while old tokens are still in use.
- Log in again after updating the secret.

---

## Razorpay Authentication Failed

### Error

```text
Authentication failed
```

### Solution

- Verify the Key ID.
- Verify the Key Secret.
- Ensure you are using **Test Mode** credentials during development.

---

## Cloudinary Upload Failed

### Solution

Verify:

- Cloud Name
- API Key
- API Secret

Also ensure your Cloudinary account is active.

---

## Maven Dependency Errors

If dependencies fail to download, clean the project and rebuild it.

```bash
.\mvnw.cmd clean install
```

or

```bash
mvn clean install
```

---

## Lombok Errors

If annotations such as `@Getter`, `@Setter`, or `@Builder` are not recognized:

- Install the Lombok plugin in your IDE.
- Enable Annotation Processing.

For IntelliJ IDEA:

```
Settings
→ Build, Execution, Deployment
→ Compiler
→ Annotation Processors
→ Enable Annotation Processing
```

---

# Stopping the Backend

To stop the application, press:

```text
CTRL + C
```

in the terminal.

---

# Next Steps

Once the backend is running successfully:

1. Start the User App.
2. Start the Guard App.
3. Start the Admin Dashboard.
4. Verify that all applications can communicate with the backend.


# Build the Project

To create a production-ready JAR file:

### Windows

```bash
.\mvnw.cmd clean package
```

### Linux / macOS

```bash
./mvnw clean package
```

The generated JAR file will be available in:

```text
target/
```

---

# Useful Maven Commands

Download dependencies

```bash
.\mvnw.cmd clean install
```

Run the application

```bash
.\mvnw.cmd spring-boot:run
```

Clean the project

```bash
.\mvnw.cmd clean
```

Run tests

```bash
.\mvnw.cmd test
```

Package the application

```bash
.\mvnw.cmd package
```

---

# API Overview

The backend exposes REST APIs for three different clients:

- User Mobile App
- Guard Mobile App
- Admin Dashboard

The APIs include modules for:

- Authentication
- Users
- Guards
- Parkings
- Bookings
- Walk-in Vehicles
- Payments
- Notifications
- Image Uploads

> Refer to the controller classes under `src/main/java/com/parking/backend/controller` for the complete list of available endpoints.

---

# Folder Description

| Folder | Description |
|---------|-------------|
| config | Spring configuration classes |
| controller | REST API controllers |
| dto | Request and response DTOs |
| exception | Custom exception handling |
| mapper | Entity and DTO mapping |
| model | JPA entities |
| repository | Spring Data JPA repositories |
| security | JWT and Spring Security configuration |
| service | Business logic |
| util | Utility classes |
| resources | Configuration files |

---

# Production Deployment

For local development, this backend runs entirely on your machine.

For production deployment, you will need to configure:

- PostgreSQL Database
- Firebase Service Account
- Razorpay Production Keys
- Cloudinary Credentials
- Environment Variables
- HTTPS
- Reverse Proxy (optional)

> **Note:** Railway (or any cloud provider) is only required when deploying the application. It is **not required** for local development.

---

# Security Best Practices

Before deploying to production:

- Never commit secrets or API keys to GitHub.
- Store sensitive values using environment variables.
- Use Razorpay Live credentials only in production.
- Use a strong JWT secret.
- Keep your Firebase Service Account JSON private.
- Regularly update project dependencies.

---

# Before Running the Backend

Verify the following:

- Java 17 or later is installed.
- PostgreSQL is installed and running.
- The `parkit` database has been created.
- `application.properties` is configured correctly.
- Firebase is configured.
- Razorpay Test credentials are added.
- Cloudinary credentials are added.
- Internet connection is available to download Maven dependencies (first run only).

---


# Support

If you encounter issues while setting up the backend:

1. Verify all configuration values.
2. Read the error message carefully.
3. Check the Common Errors section in this document.
4. Ensure all required software is installed.

---

# Backend Setup Checklist

Use this checklist before running the application.

- [ ] Java installed
- [ ] PostgreSQL installed
- [ ] Database created
- [ ] Repository cloned
- [ ] Dependencies downloaded
- [ ] `application.properties` configured
- [ ] Firebase configured
- [ ] Razorpay configured
- [ ] Cloudinary configured
- [ ] Backend starts successfully
- [ ] Database tables created
- [ ] APIs responding correctly

---

## Next Step

# Expected Result

If everything is configured correctly:

- Backend starts successfully.
- PostgreSQL connects without errors.
- Firebase initializes successfully.
- Database tables are created automatically.
- APIs are accessible at:

```text
http://localhost:8080
```

The backend is now ready to connect with the User App, Guard App, and Admin Dashboard.

