import joblib
import numpy as np
import json
import pandas as pd

def test_model():
    print("Loading model assets...")
    try:
        model = joblib.load('customer_segmentation_model.pkl')
        scaler = joblib.load('scaler.pkl')
        print("Model and scaler loaded.")
    except Exception as e:
        print(f"Error loading assets: {e}")
        return

    # Define test cases based on segment profiles
    test_cases = [
        {
            "name": "Expected: Budget Conscious (Seg 0)",
            "data": [26, 36000, 82, 13, 4] # Age, Income, Score, Freq, Recency
        },
        {
            "name": "Expected: High Value Loyal (Seg 1)",
            "data": [45, 98000, 7, 2, 124]
        },
        {
            "name": "Expected: Potential Churners (Seg 2)",
            "data": [32, 53000, 75, 11, 7]
        },
        {
            "name": "Expected: Premium Shoppers (Seg 3)",
            "data": [38, 69000, 35, 5, 54]
        }
    ]

    print("\nRunning predictions...")
    print(f"{'Test Case':<40} | {'Predicted ID':<12} | {'Result'}")
    print("-" * 70)

    for case in test_cases:
        features = np.array([case['data']])
        features_scaled = scaler.transform(features)
        prediction = model.predict(features_scaled)[0]
        
        print(f"{case['name']:<40} | {prediction:<12} | {'PASS' if str(prediction) in case['name'] else 'FAIL'}")

if __name__ == "__main__":
    test_model()
