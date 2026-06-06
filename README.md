# ShopNear — Hyperlocal Commerce Platform

ShopNear connects local customer requests with nearby shops for hyperlocal fulfillment. It supports real-time order tracking, OCR list parsing, role-based interfaces (Customer, Shop Owner, Admin), and push notifications.

---

## Technical Architecture

### Frontend (Flutter)
*   **Core**: Dart, Flutter (Material 3)
*   **State Management**: Riverpod (`flutter_riverpod`)
*   **Navigation**: GoRouter (`go_router`)
*   **HTTP Client**: Dio (`dio`)
*   **Local DB**: SharedPreferences & Hive
*   **OCR Engine**: Google ML Kit Text Recognition
*   **Location Services**: Geolocator

### Backend (Spring Boot)
*   **Core**: Java 21, Spring Boot 3.3
*   **Security**: Spring Security, JWT (jjwt)
*   **Database**: PostgreSQL 15, Spring Data JPA
*   **Migrations**: Flyway
*   **File Storage**: AWS S3 (with local mock fallback)
*   **Push Notifications**: Firebase Admin SDK
*   **Docs**: Springdoc OpenAPI (Swagger UI)

---

## Repository Structure

```
shopNear/
├── android/                         # Android Gradle configurations
├── assets/                          # Font & image assets
├── backend/                         # Spring Boot project
│   ├── src/                         # Java source & SQL migration scripts
│   ├── pom.xml                      # Maven dependencies
│   ├── Dockerfile                   # Multi-stage JVM builder
│   └── docker-compose.yml           # Database and application compose stack
├── lib/
│   ├── core/                        # Network, theme, constant singletons
│   ├── data/                        # JSON serialization models & remote datasources
│   ├── domain/                      # Entities & repository contracts
│   ├── presentation/                # Screens, state providers & common UI widgets
│   ├── routes/                      # GoRouter config
│   ├── services/                    # Background FCM, Maps & OCR services
│   └── main.dart                    # Application entry point
├── pubspec.yaml                     # Flutter package manifest
└── README.md                        # Documentation
```

---

## Getting Started: Backend

### Prerequisites
*   Java 21 JDK
*   Maven 3.9+
*   Docker & Docker Compose

### Option 1: Running with Docker Compose (Recommended)
This starts PostgreSQL and the Spring Boot backend inside containers:

```bash
cd backend
docker-compose up --build
```
The server will start on [http://localhost:8080](http://localhost:8080) and database migrations will run automatically.

### Option 2: Running Locally
1.  Start a local PostgreSQL server on port `5432` with username `postgres` and password `postgres`. Create a database named `shopnear`.
2.  Navigate to the backend directory and run:

```bash
cd backend
mvn spring-boot:run
```

### OpenAPI Documentation
Once the backend is running, you can explore, test and document all REST APIs via Swagger UI at:
*   [http://localhost:8080/swagger-ui/index.html](http://localhost:8080/swagger-ui/index.html)

---

## Getting Started: Flutter App

### Prerequisites
*   Flutter SDK 3.19.x or higher
*   Android Studio / VS Code
*   Active Android emulator or physical device

### Configuration
1.  **Firebase Settings**: Download your `google-services.json` from the Firebase Console and place it in the `android/app/` directory.
2.  **Google Maps**: Retrieve your API key and update it in `android/app/src/main/AndroidManifest.xml` and `lib/core/constants/app_constants.dart`.
3.  **Local Server Endpoint**: The default base API URL is set to `http://10.0.2.2:8080/api` for the Android emulator loopback. To call a physical device or external URL, modify `baseUrl` in `lib/core/constants/app_constants.dart`.

### Build & Run
Run the app in debug mode on your active emulator/device:

```bash
flutter pub get
flutter run
```

---

## Key App Features & Workflow

1.  **Authentication**: Users can sign up and login via email + password or Firebase Phone OTP.
2.  **GPS Discovery**: Customers specify radius filter chips. The app calls `/shops/nearby` with coordinates and lists matching approved outlets.
3.  **Grocery List OCR**: Tap the camera icon on the OCR screen to take a picture of a handwritten grocery list. It extracts text line-by-line and queries inventory.
4.  **Confirm Phase**:
    *   Customer submits items (status: `REQUEST_SENT`).
    *   Owner toggle-updates what items they have in stock and adjusts prices (status: `SHOP_REVIEWING`).
    *   Customer receives notification, selects delivery method (Self Pickup / Home Delivery) and accepts/cancels (status: `ACCEPTED` / `CANCELLED`).
5.  **Status Flow**: Owner handles the order packaging, updates to `READY` or `OUT_FOR_DELIVERY`, and then `DELIVERED`, triggering real-time stock deduction and push alerts.
6.  **Admin Panel**: Gated screens allow platform moderators to approve new shop registrations and activate/suspend users.
