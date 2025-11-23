# Customer Segmentation App - Complete Guide

## 📋 Project Overview

This project consists of two main components:

1. **ML Backend** (`ml_backend/`) - Python-based machine learning API using Flask
2. **Flutter App** (`customer_segmentation_app/`) - Mobile application for iOS/Android

## 🎯 What This App Does

The app uses machine learning to automatically categorize customers into 4 distinct segments based on their behavior:

- **Budget Conscious**: Young, engaged customers with frequent small purchases
- **High Value Loyal**: Affluent customers with premium spending potential
- **Potential Churners**: At-risk customers who may stop purchasing
- **Premium Shoppers**: High-income customers with consistent spending

## 🚀 Quick Start Guide

### Step 1: Set Up Python Backend

1. Navigate to the backend folder:

```bash
cd ml_backend
```

2. Install Python dependencies:

```bash
pip install -r requirements.txt
```

3. Train the machine learning model:

```bash
python train_model.py
```

You should see output showing 4 customer segments with their characteristics.

4. Start the API server:

```bash
python app.py
```

The API will be available at `http://localhost:5000`

### Step 2: Set Up Flutter App

1. Navigate to the Flutter app folder:

```bash
cd customer_segmentation_app
```

2. Install Flutter dependencies:

```bash
flutter pub get
```

3. **Important**: If testing on a real device, update the API URL:

   - Open `lib/services/api_service.dart`
   - Change `baseUrl` based on your setup:
     - **Android Emulator**: `http://10.0.2.2:5000`
     - **iOS Simulator**: `http://localhost:5000`
     - **Physical Device**: `http://YOUR_COMPUTER_IP:5000`

4. Run the app:

```bash
flutter run
```

Select your device when prompted.

## 📱 Using the App

### Home Screen

- Two main options: Predict Customer Segment and View All Segments
- Make sure API is running (check the info card at bottom)

### Predict Customer Segment

1. Enter customer details:

   - **Age**: 18-100 years
   - **Annual Income**: Customer's yearly income
   - **Spending Score**: 1-100 (behavioral score)
   - **Purchase Frequency**: Number of purchases per year
   - **Recency Days**: Days since last purchase

2. Tap "Predict Segment"

3. View results showing:
   - Predicted segment with confidence level
   - Customer details you entered
   - Segment profile statistics

### View All Segments

- Browse all 4 customer segments
- Expand each card to see detailed statistics
- Compare segment characteristics

## 🧪 Test Example

Try these sample customers:

**Budget Conscious Customer:**

- Age: 25
- Annual Income: 35000
- Spending Score: 85
- Purchase Frequency: 14
- Recency Days: 2

**Premium Shopper:**

- Age: 38
- Annual Income: 67000
- Spending Score: 38
- Purchase Frequency: 6
- Recency Days: 47

**High Value Customer (Low Activity):**

- Age: 47
- Annual Income: 103000
- Spending Score: 5
- Purchase Frequency: 1
- Recency Days: 135

## 📊 Dataset Information

The model is trained on 100 sample customers with features:

- **age**: Customer age
- **annual_income**: Yearly income in dollars
- **spending_score**: Behavioral score (1-100)
- **purchase_frequency**: Purchases per year
- **recency_days**: Days since last purchase

Dataset file: `ml_backend/customer_data.csv`

## 🔧 Technical Details

### Machine Learning

- **Algorithm**: K-Means Clustering
- **Features**: 5 numerical features (age, income, spending score, frequency, recency)
- **Preprocessing**: StandardScaler for feature normalization
- **Model Output**: 4 customer segments with confidence scores

### API Endpoints

**GET /health**

```json
{
  "status": "healthy",
  "message": "API is running and model is loaded"
}
```

**GET /segments**

```json
{
  "success": true,
  "segments": [...]
}
```

**POST /predict**
Request:

```json
{
  "age": 30,
  "annual_income": 50000,
  "spending_score": 75,
  "purchase_frequency": 10,
  "recency_days": 5
}
```

Response:

```json
{
  "success": true,
  "prediction": {
    "segment_id": 0,
    "segment_name": "Budget Conscious",
    "confidence": 87.5,
    "profile": {...},
    "input_data": {...}
  }
}
```

### Flutter Architecture

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── customer.dart
│   ├── segment.dart
│   └── prediction.dart
├── services/                 # Business logic
│   └── api_service.dart     # API communication
└── screens/                  # UI screens
    ├── home_screen.dart
    ├── predict_screen.dart
    ├── result_screen.dart
    └── segments_screen.dart
```

## 🐛 Troubleshooting

### API Not Connecting

**Problem**: App shows "Error: Failed to predict segment"

**Solutions**:

1. Verify API is running: Open `http://localhost:5000/health` in browser
2. Check firewall: Allow port 5000
3. For physical device:
   - Ensure device and computer are on same WiFi
   - Update API URL with computer's IP address
   - Find IP: `ipconfig` (Windows) or `ifconfig` (Mac/Linux)

### Model Not Loading

**Problem**: API returns "Model not loaded"

**Solution**:

1. Ensure you ran `python train_model.py`
2. Check these files exist in `ml_backend/`:
   - `customer_segmentation_model.pkl`
   - `scaler.pkl`
   - `segment_profiles.json`
   - `feature_names.json`

### Flutter Build Issues

**Problem**: Build errors or dependency issues

**Solutions**:

```bash
flutter clean
flutter pub get
flutter run
```

### API CORS Issues

**Problem**: "CORS policy" errors

**Solution**: The Flask API already has CORS enabled via `flask-cors`. If issues persist, restart the API server.

## 📈 Extending the App

### Add More Features

1. **History Tracking**: Store previous predictions
2. **Batch Upload**: Predict multiple customers from CSV
3. **Visualization**: Add charts showing segment distribution
4. **Export**: Save predictions to file

### Improve the Model

1. **More Data**: Add more customers to `customer_data.csv`
2. **More Features**: Include additional customer attributes
3. **Different Algorithms**: Try DBSCAN, Hierarchical Clustering
4. **Hyperparameter Tuning**: Optimize number of clusters

### Deploy to Production

1. **Backend**: Deploy Flask API to cloud (AWS, GCP, Heroku)
2. **Database**: Store customers and predictions in PostgreSQL
3. **Authentication**: Add user login and API keys
4. **App Store**: Prepare Flutter app for iOS/Android stores

## 📚 Technology Stack

**Backend:**

- Python 3.x
- Flask (Web framework)
- scikit-learn (Machine learning)
- pandas (Data processing)
- NumPy (Numerical operations)

**Frontend:**

- Flutter (UI framework)
- Dart (Programming language)
- HTTP package (API calls)
- Material Design (UI components)

## 📄 Project Structure

```
mcapp/
├── ml_backend/
│   ├── app.py                    # Flask API server
│   ├── train_model.py            # Model training script
│   ├── customer_data.csv         # Dataset
│   ├── requirements.txt          # Python dependencies
│   ├── customer_segmentation_model.pkl  # Trained model
│   ├── scaler.pkl                # Feature scaler
│   ├── segment_profiles.json     # Segment statistics
│   └── README.md
│
└── customer_segmentation_app/
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   ├── services/
    │   └── screens/
    ├── pubspec.yaml
    └── README.md
```

## 🎓 Learning Resources

- **K-Means Clustering**: https://scikit-learn.org/stable/modules/clustering.html
- **Flask API**: https://flask.palletsprojects.com/
- **Flutter**: https://flutter.dev/docs
- **Customer Segmentation**: https://www.optimizely.com/optimization-glossary/customer-segmentation/

## 📝 Notes

- The model is trained on sample data for demonstration purposes
- For production use, train on real customer data
- Retrain the model periodically as customer behavior changes
- Consider data privacy and security when handling customer information

## ✅ Success Checklist

- [ ] Python dependencies installed
- [ ] Model trained successfully
- [ ] API server running on port 5000
- [ ] Flutter dependencies installed
- [ ] API URL configured correctly
- [ ] App running on device/emulator
- [ ] Successfully predicted a customer segment
- [ ] Viewed all segments

## 🎉 Congratulations!

You now have a fully functional customer segmentation app powered by machine learning!

For questions or issues, refer to the README files in each folder or check the troubleshooting section above.
