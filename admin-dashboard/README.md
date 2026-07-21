# 💻 ParkIt Admin Dashboard

The **ParkIt Admin Dashboard** is the web-based administration portal of the **ParkIt Smart Parking Management System**. It enables administrators to manage parking locations, users, guards, bookings, tariffs, announcements, and revenue through a modern and responsive interface.

The dashboard is built using **React**, **Vite**, and **Tailwind CSS**, and communicates securely with the ParkIt Spring Boot backend using REST APIs with JWT-based authentication.

---

## ✨ Features

- Secure Admin Login
- JWT Authentication with Automatic Token Refresh
- Dashboard Overview
- User Management
- User Details
- Guard Management
- Parking Management
- Add Parking
- Edit Parking
- Parking Details
- Tariff Management
- Booking Management
- Booking Details
- Revenue Dashboard
- Revenue Transactions
- Announcement Management
- Responsive User Interface
- Interactive Charts and Analytics

---

## 🛠 Technology Stack

| Category | Technology |
|----------|------------|
| Framework | React 19 |
| Build Tool | Vite |
| Styling | Tailwind CSS 4 |
| Routing | React Router DOM |
| HTTP Client | Axios |
| Charts | Recharts |
| Authentication | JWT + Refresh Tokens |
| Backend | Spring Boot REST API |

---

## 📋 Prerequisites

Before running the dashboard, install the following software:

- Node.js (Latest LTS Version)
- npm
- Git
- Visual Studio Code (Recommended)

Verify the installation:

```bash
node -v

npm -v
```

---

## 📂 Project Structure

```text
admin-dashboard/
│
├── public/
├── src/
│   ├── components/
│   ├── pages/
│   ├── services/
│   ├── assets/
│   ├── App.jsx
│   └── main.jsx
├── package.json
├── vite.config.js
└── README.md
```

---

## 📦 Main Dependencies

The dashboard uses the following major packages:

| Package | Purpose |
|---------|---------|
| react | User Interface |
| react-router-dom | Routing |
| axios | API Communication |
| recharts | Dashboard Charts |
| lucide-react | Icons |
| tailwindcss | Styling |
| vite | Development & Build Tool |

---

## 👨‍💼 Dashboard Modules

The Admin Dashboard provides the following modules:

- Admin Authentication
- Dashboard
- User Management
- Guard Management
- Parking Management
- Parking Details
- Tariff Management
- Booking Management
- Revenue Analytics
- Revenue Transactions
- Announcement Management



---

# 🚀 Installation

## 1. Clone the Repository

Clone the ParkIt repository from GitHub:

```bash
git clone https://github.com/SalmanSalman-786/parkit-v2.git
```

Navigate to the Admin Dashboard directory:

```bash
cd parkit-v2/admin-dashboard
```

---

## 2. Install Dependencies

Install all required packages:

```bash
npm install
```

This will install React, Vite, Axios, Tailwind CSS, React Router, Recharts, and all other project dependencies.

---

# ⚙️ Backend Configuration

The Admin Dashboard communicates with the ParkIt Spring Boot backend through REST APIs.

Open the API configuration file:

```text
src/services/api.js
```

Update the backend URL according to your environment.

### Local Development

```javascript
baseURL: "http://localhost:8080/api"
```

If using a backend running on another computer in the same network:

```javascript
baseURL: "http://YOUR_LOCAL_IP:8080/api"
```

Example:

```javascript
baseURL: "http://192.168.1.10:8080/api"
```

---

### Production Deployment

When connecting to the deployed backend, use your production backend URL.

Example:

```javascript
baseURL: "https://your-backend-domain/api"
```

Replace it with your deployed backend URL before creating a production build.

---

# ▶️ Running the Dashboard

Start the development server:

```bash
npm run dev
```

Vite will start a local development server.

Example output:

```text
Local:   http://localhost:5173/
```

Open the displayed URL in your browser.

---

# 🔐 Authentication

The Admin Dashboard uses secure JWT-based authentication.

Authentication features include:

- JWT Access Tokens
- Refresh Tokens
- Automatic Access Token Refresh
- Protected API Requests
- Automatic Logout after Refresh Token Expiry

Administrators can log in using valid administrator credentials created in the backend.

---

# 🔄 Automatic Token Refresh

The dashboard automatically handles expired access tokens.

When an access token expires:

1. The dashboard sends the stored refresh token to the backend.
2. A new access token is generated.
3. The original API request is automatically retried.
4. The administrator remains logged in without interruption.

If the refresh token has expired or is invalid:

- Local authentication data is cleared.
- The administrator is redirected to the login page.

---

# 📦 Production Build

To generate an optimized production build:

```bash
npm run build
```

The compiled application will be generated inside the:

```text
dist/
```

directory.

---

# 👀 Preview Production Build

To preview the production build locally:

```bash
npm run preview
```

This starts a local server using the generated production files.

---

# 📥 Updating Dependencies

To update installed packages:

```bash
npm update
```

To install a newly added package:

```bash
npm install package-name
```

Example:

```bash
npm install axios
```

---

# 📁 Important Files

| File | Description |
|------|-------------|
| `package.json` | Project dependencies and scripts |
| `vite.config.js` | Vite configuration |
| `src/main.jsx` | Application entry point |
| `src/App.jsx` | Route configuration |
| `src/services/api.js` | Backend API configuration |
| `src/pages` | Dashboard pages |
| `src/components` | Reusable React components |

---


---

# 🖥️ Using the Admin Dashboard

After logging in successfully, administrators can access the following modules.

---

## Dashboard

The Dashboard provides an overview of the entire parking management system, including:

- Total Users
- Total Guards
- Total Parking Locations
- Active Bookings
- Parking Occupancy
- Revenue Statistics
- Recent Activity
- System Analytics

---

## User Management

Administrators can:

- View all registered users
- Search users
- View user profiles
- Monitor booking history
- Manage user accounts

---

## Guard Management

Administrators can:

- View all guards
- Add new guards
- Assign guards to parking locations
- Update guard information
- Remove guard accounts

---

## Parking Management

The Parking module allows administrators to:

- View all parking locations
- Add new parking locations
- Edit parking information
- Upload parking images
- Configure parking capacity
- Manage parking availability

---

## Parking Details

Each parking location provides detailed information, including:

- Parking Information
- Capacity
- Booking Capacity
- Current Occupancy
- Assigned Guards
- Images
- Revenue Summary

---

## Tariff Management

Administrators can configure parking charges, including:

- Hourly Rates
- Daily Rates
- Booking Charges
- Assurance Deposits
- Fine Amounts

---

## Booking Management

The Booking module allows administrators to:

- View all bookings
- Search bookings
- Filter by booking status
- View booking details
- Monitor active bookings

---

## Revenue Management

Revenue analytics include:

- Total Revenue
- Booking Revenue
- Fine Collection
- Daily Revenue
- Monthly Revenue
- Transaction History

Interactive charts provide a visual overview of system performance.

---

## Announcement Management

Administrators can create announcements that are delivered to users through the ParkIt mobile application.

---

# 📂 Important Directories

| Directory | Description |
|-----------|-------------|
| `src/pages` | Dashboard pages |
| `src/components` | Reusable UI components |
| `src/services` | API communication |
| `src/assets` | Images and static resources |
| `public` | Public assets |
| `dist` | Production build output |

---

# 🔒 Security Notes

For security purposes:

- Do not commit API keys or secrets.
- Never commit authentication tokens.
- Always use HTTPS when connecting to the production backend.
- Keep dependencies updated.
- Restrict dashboard access to authorized administrators only.
- Store sensitive configuration outside the source code whenever possible.

---

# 🔧 Troubleshooting

## Unable to Connect to Backend

If API requests fail:

- Verify the backend server is running.
- Check the backend URL configured in `src/services/api.js`.
- Ensure the backend is accessible from your network.
- Verify CORS configuration if running locally.

---

## Login Failed

If administrator login fails:

- Verify administrator credentials.
- Ensure the backend authentication service is running.
- Check whether the administrator account exists.

---

## Build Errors

If build errors occur:

```bash
npm install

npm run build
```

If issues persist:

```bash
rm -rf node_modules

npm install
```

Windows PowerShell:

```powershell
Remove-Item node_modules -Recurse -Force

npm install
```

---

## Dependency Issues

To update dependencies:

```bash
npm update
```

If package installation fails:

```bash
npm install
```

---

# ✅ Expected Result

After completing the setup successfully, you should be able to:

- Log in as an administrator.
- Access the Dashboard.
- Manage users and guards.
- Manage parking locations.
- Configure parking tariffs.
- View booking details.
- Monitor revenue analytics.
- Create announcements.
- Build the application for production deployment.

---

# ☑️ Setup Checklist

Before running the Admin Dashboard, verify the following:

- Node.js installed
- npm installed
- Git installed
- Backend server running or production backend configured
- Administrator account available
- Project dependencies installed using `npm install`

---



For backend setup instructions, refer to the `backend-postgreSQL/README.md` included in this repository.
