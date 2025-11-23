# Customer Segmentation Flutter App

A Flutter mobile application for dynamic customer segmentation using machine learning.

## Features

- **Predict Customer Segment**: Input customer data and get real-time segmentation predictions
- **View All Segments**: Browse all customer segments with detailed statistics
- **ML-Powered**: Uses K-Means clustering model trained on customer behavior data
- **Real-time API**: Connects to Flask backend for predictions

## Prerequisites

1. **Flutter SDK**: Install from [flutter.dev](https://flutter.dev)
2. **Python Backend**: The ML backend must be running
3. **Android/iOS Emulator or Physical Device**

## Setup Instructions

### 1. Install Dependencies

```bash
cd customer_segmentation_app
flutter pub get
```

### 2. Start the Backend API

Before running the app, make sure the Flask API is running:

```bash
cd ../ml_backend
python app.py
```

The API should be running at `http://localhost:5000`

### 3. Configure API URL

If testing on a real device, update the API URL in `lib/services/api_service.dart`:

```dart
// For Android Emulator
static const String baseUrl = 'http://10.0.2.2:5000';

// For iOS Simulator
static const String baseUrl = 'http://localhost:5000';

// For Physical Device (replace with your computer's IP)
static const String baseUrl = 'http://192.168.1.XXX:5000';
```

To find your computer's IP:

- **Windows**: Run `ipconfig` in Command Prompt
- **macOS/Linux**: Run `ifconfig` in Terminal

### 4. Run the App

```bash
flutter run
```

Select your target device (emulator or physical device) when prompted.

## App Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── customer.dart        # Customer data model
│   ├── segment.dart         # Segment profile model
│   └── prediction.dart      # Prediction result model
├── services/
│   └── api_service.dart     # API communication service
└── screens/
    ├── home_screen.dart     # Home screen with navigation
    ├── predict_screen.dart  # Customer data input form
    ├── result_screen.dart   # Prediction result display
    └── segments_screen.dart # All segments overview
```

## Customer Segments

The app identifies 4 customer segments:

1. **Budget Conscious** (Blue)

   - Young customers with lower income
   - High engagement and frequent purchases
   - Low spending per transaction

2. **High Value Loyal** (Purple)

   - Older, affluent customers
   - Very low recent activity
   - Premium income levels

3. **Potential Churners** (Orange)

   - Mid-range customers
   - Good historical spending
   - Risk of losing engagement

4. **Premium Shoppers** (Green)
   - Higher income bracket
   - Moderate spending and engagement
   - Consistent purchase patterns

## API Endpoints Used

- `GET /health` - Check API status
- `GET /segments` - Fetch all segment profiles
- `POST /predict` - Predict customer segment

## Input Fields

- **Age**: Customer age (18-100)
- **Annual Income**: Yearly income in dollars
- **Spending Score**: Score from 1-100 based on behavior
- **Purchase Frequency**: Number of purchases per year
- **Recency Days**: Days since last purchase

## Troubleshooting

### API Connection Issues

1. Ensure the Flask API is running
2. Check firewall settings allow port 5000
3. Verify correct API URL for your device type
4. For physical devices, ensure device and computer are on same network

### Build Issues

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Dependencies Issues

```bash
# Update dependencies
flutter pub upgrade
```

## Screenshots

The app includes:

- Home screen with navigation options
- Form for entering customer data
- Beautiful result screen with predictions
- Segments overview with statistics

## Technologies Used

- **Flutter**: UI framework
- **Dart**: Programming language
- **HTTP Package**: API communication
- **Material Design**: UI components
- **Flask API**: Backend predictions

## License

This project is for educational purposes.
