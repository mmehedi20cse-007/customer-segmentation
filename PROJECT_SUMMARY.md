# Project Summary

## What You Have

### 1. ML Backend (Python + Flask)

- **Location**: `ml_backend/`
- **Dataset**: 100 sample customers with 5 features
- **Model**: K-Means clustering with 4 segments
- **API**: Flask REST API on port 5000
- **Files**:
  - `train_model.py` - Trains the segmentation model
  - `app.py` - Flask API server
  - `customer_data.csv` - Sample dataset
  - `requirements.txt` - Python dependencies

### 2. Flutter Mobile App

- **Location**: `customer_segmentation_app/`
- **Features**:
  - Predict customer segment from input data
  - View all segment profiles
  - Beautiful Material Design UI
  - Real-time API communication
- **Structure**:
  - Models: Customer, Segment, Prediction
  - Services: API communication
  - Screens: Home, Predict, Result, Segments

## Customer Segments

1. **Budget Conscious** (30 customers)

   - Young, engaged, frequent buyers
   - Low income, high interaction

2. **High Value Loyal** (28 customers)

   - Older, affluent customers
   - Low recent activity, premium potential

3. **Potential Churners** (29 customers)

   - Mid-range engagement
   - Risk of losing engagement

4. **Premium Shoppers** (13 customers)
   - High income, moderate spending
   - Consistent purchase patterns

## How to Run

### Backend:

1. `cd ml_backend`
2. `pip install -r requirements.txt`
3. `python train_model.py` (first time only)
4. `python app.py`

Or simply double-click: `start_backend.bat`

### Flutter App:

1. `cd customer_segmentation_app`
2. `flutter pub get`
3. Update API URL in `lib/services/api_service.dart` if needed
4. `flutter run`

## Next Steps

1. **Test the app** with sample customers
2. **Customize** the dataset with your own data
3. **Deploy** the API to a cloud service
4. **Enhance** with additional features (history, charts, export)
5. **Publish** to App Store/Play Store

## Tech Stack

- Python, Flask, scikit-learn, pandas
- Flutter, Dart, Material Design
- K-Means clustering algorithm
- REST API architecture
