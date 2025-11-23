from flask import Flask, request, jsonify
from flask_cors import CORS
import joblib
import numpy as np
import json
import os

app = Flask(__name__)
CORS(app)

# Load the trained model and scaler
model = None
scaler = None
segment_profiles = None
feature_names = None

def load_model_assets():
    global model, scaler, segment_profiles, feature_names
    try:
        model = joblib.load('customer_segmentation_model.pkl')
        scaler = joblib.load('scaler.pkl')
        
        with open('segment_profiles.json', 'r') as f:
            segment_profiles = json.load(f)
        
        with open('feature_names.json', 'r') as f:
            feature_names = json.load(f)
        
        print("Model assets loaded successfully!")
        return True
    except Exception as e:
        print(f"Error loading model assets: {e}")
        return False

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    if model is not None and scaler is not None:
        return jsonify({
            'status': 'healthy',
            'message': 'API is running and model is loaded'
        }), 200
    else:
        return jsonify({
            'status': 'unhealthy',
            'message': 'Model not loaded'
        }), 503

@app.route('/segments', methods=['GET'])
def get_segments():
    """Get all segment profiles"""
    if segment_profiles is None:
        return jsonify({'error': 'Segment profiles not loaded'}), 500
    
    return jsonify({
        'success': True,
        'segments': segment_profiles
    }), 200

@app.route('/predict', methods=['POST'])
def predict_segment():
    """Predict customer segment based on input features"""
    try:
        # Get JSON data from request
        data = request.get_json()
        
        if not data:
            return jsonify({'error': 'No data provided'}), 400
        
        # Extract features in the correct order
        required_features = ['age', 'annual_income', 'spending_score', 
                           'purchase_frequency', 'recency_days']
        
        missing_features = [f for f in required_features if f not in data]
        if missing_features:
            return jsonify({
                'error': f'Missing required features: {", ".join(missing_features)}'
            }), 400
        
        # Create feature array
        features = np.array([[
            float(data['age']),
            float(data['annual_income']),
            float(data['spending_score']),
            float(data['purchase_frequency']),
            float(data['recency_days'])
        ]])
        
        # Scale features
        features_scaled = scaler.transform(features)
        
        # Predict segment
        segment_id = int(model.predict(features_scaled)[0])
        
        # Get segment profile
        segment_profile = next(
            (s for s in segment_profiles if s['segment_id'] == segment_id),
            None
        )
        
        if segment_profile is None:
            return jsonify({'error': 'Segment profile not found'}), 500
        
        # Calculate distances to all cluster centers for confidence
        distances = model.transform(features_scaled)[0]
        confidence = float(1 - (distances[segment_id] / np.sum(distances)))
        
        response = {
            'success': True,
            'prediction': {
                'segment_id': segment_id,
                'segment_name': segment_profile['segment_name'],
                'confidence': round(confidence * 100, 2),
                'profile': segment_profile
            },
            'input_data': {
                'age': data['age'],
                'annual_income': data['annual_income'],
                'spending_score': data['spending_score'],
                'purchase_frequency': data['purchase_frequency'],
                'recency_days': data['recency_days']
            }
        }
        
        return jsonify(response), 200
        
    except ValueError as e:
        return jsonify({'error': f'Invalid data type: {str(e)}'}), 400
    except Exception as e:
        return jsonify({'error': f'Prediction failed: {str(e)}'}), 500

@app.route('/batch-predict', methods=['POST'])
def batch_predict():
    """Predict segments for multiple customers"""
    try:
        data = request.get_json()
        
        if not data or 'customers' not in data:
            return jsonify({'error': 'No customer data provided'}), 400
        
        customers = data['customers']
        predictions = []
        
        for idx, customer in enumerate(customers):
            required_features = ['age', 'annual_income', 'spending_score', 
                               'purchase_frequency', 'recency_days']
            
            missing_features = [f for f in required_features if f not in customer]
            if missing_features:
                predictions.append({
                    'index': idx,
                    'error': f'Missing features: {", ".join(missing_features)}'
                })
                continue
            
            features = np.array([[
                float(customer['age']),
                float(customer['annual_income']),
                float(customer['spending_score']),
                float(customer['purchase_frequency']),
                float(customer['recency_days'])
            ]])
            
            features_scaled = scaler.transform(features)
            segment_id = int(model.predict(features_scaled)[0])
            
            segment_profile = next(
                (s for s in segment_profiles if s['segment_id'] == segment_id),
                None
            )
            
            predictions.append({
                'index': idx,
                'segment_id': segment_id,
                'segment_name': segment_profile['segment_name'] if segment_profile else 'Unknown',
                'customer_data': customer
            })
        
        return jsonify({
            'success': True,
            'predictions': predictions,
            'total_processed': len(predictions)
        }), 200
        
    except Exception as e:
        return jsonify({'error': f'Batch prediction failed: {str(e)}'}), 500

if __name__ == '__main__':
    print("Loading model assets...")
    if load_model_assets():
        print("Starting Flask API server...")
        print("API will be available at http://localhost:5000")
        print("\nAvailable endpoints:")
        print("  GET  /health - Health check")
        print("  GET  /segments - Get all segment profiles")
        print("  POST /predict - Predict single customer segment")
        print("  POST /batch-predict - Predict multiple customer segments")
        app.run(debug=True, host='0.0.0.0', port=5000)
    else:
        print("Failed to load model assets. Please train the model first.")
        print("Run: python train_model.py")
