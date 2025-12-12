# SegroBin Saarthi 🌱

**SegroBin Saarthi** is a comprehensive IoT-enabled waste management platform designed to streamline waste segregation, collection, and monitoring across the state of **Odisha**. 

The application serves two distinct user groups within a single ecosystem:
1.  **Households**: For tracking personal waste generation, segregation habits, and earning eco-incentives.
2.  **Administration**: A hierarchical dashboard system for State, District, and Block-level officials to monitor real-time waste metrics.

---

## 🚀 Key Features

### 🏛️ Administrative Dashboards
Real-time command centers tailored to the user's jurisdiction:
-   **State Dashboard**: High-level overview of total waste processing, participating districts, and segregation trends across Odisha.
-   **District Dashboard**: Performance metrics for a specific district (e.g., Khurda, Cuttack) with granular block-level compliance data.
-   **Block/Municipality Dashboard**: Localized view for ground-level administrators to monitor daily collection and household compliance.

### 🏡 Household Features
-   **Smart Bin Integration**: Track segregation accuracy (Wet vs Dry vs Hazardous).
-   **Incentives**: Earn points for correct waste segregation habits.
-   **Logs**: View historical waste disposal logs.

### ⚡ Real-time Data Pipeline
-   The app is powered by **Cloud Firestore** for instant data synchronization.
-   Data flows from IoT devices (simulated) $\rightarrow$ Cloud $\rightarrow$ Admin Dashboards with sub-second latency.

### 🛠️ Developer Tools
-   **Data Simulator**: Built-in tool to generate realistic dummy traffic (waste collection events) to test dashboard reactivity without physical IoT hardware.

---

## 🛠️ Technology Stack

-   **Framework**: [Flutter](https://flutter.dev/) (Dart)
-   **Backend**: [Firebase](https://firebase.google.com/)
    -   **Authentication**: Role-based access control.
    -   **Firestore**: NoSQL database for real-time streams.
-   **Visualization**: `fl_chart` for dynamic bar and pie charts.
-   **State Management**: `Provider`.
-   **Design**: Custom Eco-friendly theme using `GoogleFonts` (Outfit).

---

## 🏗️ Getting Started

### Prerequisites
-   Flutter SDK (Version 3.0+)
-   Dart SDK
-   A Firebase Project configuration (`firebase_options.dart`)

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/jagankswain/segrobin_saarthi.git
    cd segrobin_saarthi
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the application:**
    ```bash
    flutter run
    ```

---

## 🚦 How to Use

### 1. Authentication & Roles
The app routes users based on their selected role during Sign Up:
-   **State Department**: Route $\rightarrow$ `StateDashboard`
-   **District Department**: Route $\rightarrow$ `DistrictDashboard`
-   **Block Municipality**: Route $\rightarrow$ `BlockDashboard`
-   **Household**: Route $\rightarrow$ `Main App` (Bins, Logs, Incentives)

### 2. Using the Simulator (Demo Mode)
To see the charts move in real-time without connecting a physical smart bin:
1.  On the **Login Screen**, tap the small **< > (Developer)** icon in the top-right corner.
2.  Select **"Start Live Traffic"**.
3.  Go back and log in as an administrator (e.g., Role: District Dept, District: Khurda).
4.  Watch the widgets update automatically as simulated data flows in!

---

## 📂 Project Structure

-   `lib/screens/auth`: Login, Signup, and Routing Wrapper.
-   `lib/screens/dashboards`: The three admin dashboard implementations.
-   `lib/screens/admin`: The Data Simulator tool.
-   `lib/services`: Services for Auth, Firestore Data, and MQTT.
-   `lib/utils`: `OdishaData` utility containing district/block lists and dummy generators.

---

## 🤝 Contributing
1.  Fork the Project
2.  Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3.  Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4.  Push to the Branch (`git push origin feature/AmazingFeature`)
5.  Open a Pull Request
