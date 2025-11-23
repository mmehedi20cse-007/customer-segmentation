# Customer Segmentation ML Backend

This is the machine learning backend for the customer segmentation Flutter app.

## Setup

1. Install Python dependencies:

```bash
pip install -r requirements.txt
```

2. Train the model:

```bash
python train_model.py
```

3. Start the Flask API:

```bash
python app.py
```

The API will be available at `http://localhost:5000`

## API Endpoints

### GET /health

Check if the API is running and model is loaded.

### GET /segments

Get all customer segment profiles.

### POST /predict

Predict customer segment for a single customer.

**Request body:**

```json
{
  "age": 30,
  "annual_income": 50000,
  "spending_score": 75,
  "purchase_frequency": 10,
  "recency_days": 5
}
```

### POST /batch-predict

Predict customer segments for multiple customers.

**Request body:**

```json
{
  "customers": [
    {
      "age": 30,
      "annual_income": 50000,
      "spending_score": 75,
      "purchase_frequency": 10,
      "recency_days": 5
    }
  ]
}
```

## Dataset

The dataset includes 100 sample customers with the following features:

- **age**: Customer age
- **annual_income**: Annual income in dollars
- **spending_score**: Score (1-100) based on spending behavior
- **purchase_frequency**: Number of purchases per year
- **recency_days**: Days since last purchase

## Model

Uses K-Means clustering with 4 segments:

1. **Budget Conscious** - Low income, low spending
2. **High Value Loyal** - High spending, frequent purchases
3. **Potential Churners** - High recency, low engagement
4. **Premium Shoppers** - High income, high spending
