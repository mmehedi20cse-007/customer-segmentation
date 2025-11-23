import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans
import joblib
import json

# Load the dataset
df = pd.read_csv('customer_data.csv')

# Select features for segmentation
features = ['age', 'annual_income', 'spending_score', 'purchase_frequency', 'recency_days']
X = df[features]

# Standardize the features
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# Determine optimal number of clusters using elbow method
inertias = []
K_range = range(2, 11)
for k in K_range:
    kmeans = KMeans(n_clusters=k, random_state=42, n_init=10)
    kmeans.fit(X_scaled)
    inertias.append(kmeans.inertia_)

# Train the final model with 4 clusters (typical customer segments)
n_clusters = 4
kmeans = KMeans(n_clusters=n_clusters, random_state=42, n_init=10)
kmeans.fit(X_scaled)

# Add cluster labels to the dataset
df['segment'] = kmeans.labels_

# Analyze each segment
segment_profiles = []
segment_names = [
    "Budget Conscious",
    "High Value Loyal",
    "Potential Churners",
    "Premium Shoppers"
]

for i in range(n_clusters):
    segment_data = df[df['segment'] == i]
    profile = {
        'segment_id': int(i),
        'segment_name': segment_names[i],
        'count': int(len(segment_data)),
        'avg_age': float(segment_data['age'].mean()),
        'avg_income': float(segment_data['annual_income'].mean()),
        'avg_spending_score': float(segment_data['spending_score'].mean()),
        'avg_purchase_frequency': float(segment_data['purchase_frequency'].mean()),
        'avg_recency_days': float(segment_data['recency_days'].mean())
    }
    segment_profiles.append(profile)

print("\n=== Customer Segmentation Model Training Complete ===\n")
print(f"Total customers: {len(df)}")
print(f"Number of segments: {n_clusters}\n")

for profile in segment_profiles:
    print(f"Segment {profile['segment_id']}: {profile['segment_name']}")
    print(f"  Count: {profile['count']}")
    print(f"  Avg Age: {profile['avg_age']:.1f}")
    print(f"  Avg Income: ${profile['avg_income']:.0f}")
    print(f"  Avg Spending Score: {profile['avg_spending_score']:.1f}")
    print(f"  Avg Purchase Frequency: {profile['avg_purchase_frequency']:.1f}")
    print(f"  Avg Recency: {profile['avg_recency_days']:.1f} days\n")

# Save the model and scaler
joblib.dump(kmeans, 'customer_segmentation_model.pkl')
joblib.dump(scaler, 'scaler.pkl')

# Save segment profiles for reference
with open('segment_profiles.json', 'w') as f:
    json.dump(segment_profiles, f, indent=2)

# Save feature names for API
with open('feature_names.json', 'w') as f:
    json.dump(features, f)

print("Model, scaler, and segment profiles saved successfully!")
print("Files created:")
print("  - customer_segmentation_model.pkl")
print("  - scaler.pkl")
print("  - segment_profiles.json")
print("  - feature_names.json")
