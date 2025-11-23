# API Testing Guide

## Test the API using PowerShell or Browser

### 1. Health Check (Browser or PowerShell)

**Browser**: Navigate to `http://localhost:5000/health`

**PowerShell**:

```powershell
Invoke-RestMethod -Uri "http://localhost:5000/health" -Method Get
```

Expected response:

```json
{
  "status": "healthy",
  "message": "API is running and model is loaded"
}
```

### 2. Get All Segments

**Browser**: Navigate to `http://localhost:5000/segments`

**PowerShell**:

```powershell
Invoke-RestMethod -Uri "http://localhost:5000/segments" -Method Get | ConvertTo-Json -Depth 10
```

### 3. Predict Customer Segment

**PowerShell**:

```powershell
$customer = @{
    age = 30
    annual_income = 50000
    spending_score = 75
    purchase_frequency = 10
    recency_days = 5
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $customer -ContentType "application/json" | ConvertTo-Json -Depth 10
```

### 4. Test Different Customer Types

#### Budget Conscious Customer

```powershell
$budget = @{
    age = 25
    annual_income = 35000
    spending_score = 85
    purchase_frequency = 14
    recency_days = 2
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $budget -ContentType "application/json"
```

#### High Value Customer

```powershell
$highValue = @{
    age = 47
    annual_income = 103000
    spending_score = 5
    purchase_frequency = 1
    recency_days = 135
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $highValue -ContentType "application/json"
```

#### Premium Shopper

```powershell
$premium = @{
    age = 38
    annual_income = 67000
    spending_score = 38
    purchase_frequency = 6
    recency_days = 47
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $premium -ContentType "application/json"
```

#### Potential Churner

```powershell
$churner = @{
    age = 32
    annual_income = 53000
    spending_score = 75
    purchase_frequency = 11
    recency_days = 7
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $churner -ContentType "application/json"
```

### 5. Batch Predict (Multiple Customers)

```powershell
$batchData = @{
    customers = @(
        @{
            age = 25
            annual_income = 35000
            spending_score = 85
            purchase_frequency = 14
            recency_days = 2
        },
        @{
            age = 47
            annual_income = 103000
            spending_score = 5
            purchase_frequency = 1
            recency_days = 135
        },
        @{
            age = 38
            annual_income = 67000
            spending_score = 38
            purchase_frequency = 6
            recency_days = 47
        }
    )
} | ConvertTo-Json -Depth 10

Invoke-RestMethod -Uri "http://localhost:5000/batch-predict" -Method Post -Body $batchData -ContentType "application/json" | ConvertTo-Json -Depth 10
```

## Using cURL (Alternative)

If you have cURL installed:

### Health Check

```bash
curl http://localhost:5000/health
```

### Get Segments

```bash
curl http://localhost:5000/segments
```

### Predict Segment

```bash
curl -X POST http://localhost:5000/predict \
  -H "Content-Type: application/json" \
  -d '{"age":30,"annual_income":50000,"spending_score":75,"purchase_frequency":10,"recency_days":5}'
```

## Expected Response Format

### Prediction Response

```json
{
  "success": true,
  "prediction": {
    "segment_id": 0,
    "segment_name": "Budget Conscious",
    "confidence": 87.5,
    "profile": {
      "segment_id": 0,
      "segment_name": "Budget Conscious",
      "count": 30,
      "avg_age": 26.3,
      "avg_income": 36100.0,
      "avg_spending_score": 81.8,
      "avg_purchase_frequency": 13.0,
      "avg_recency_days": 3.7
    },
    "input_data": {
      "age": 30,
      "annual_income": 50000,
      "spending_score": 75,
      "purchase_frequency": 10,
      "recency_days": 5
    }
  }
}
```

## Troubleshooting

### Connection Refused

- Ensure API is running: `python app.py`
- Check port 5000 is not in use by another application

### Invalid Data Format

- Ensure all fields are numbers
- All required fields must be present
- Check JSON syntax is correct

### Model Not Loaded

- Run `python train_model.py` first
- Check model files exist in `ml_backend/` folder

## Performance Testing

Test API response time:

```powershell
Measure-Command {
    $customer = @{
        age = 30
        annual_income = 50000
        spending_score = 75
        purchase_frequency = 10
        recency_days = 5
    } | ConvertTo-Json

    Invoke-RestMethod -Uri "http://localhost:5000/predict" -Method Post -Body $customer -ContentType "application/json"
}
```

Typical response time: 10-50ms
