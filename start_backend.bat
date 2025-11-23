@echo off
echo ================================
echo Customer Segmentation API Server
echo ================================
echo.

cd /d "%~dp0ml_backend"

echo Checking if model files exist...
if not exist "customer_segmentation_model.pkl" (
    echo Model not found. Training model first...
    echo.
    python train_model.py
    echo.
    if errorlevel 1 (
        echo Error training model!
        pause
        exit /b 1
    )
    echo Model trained successfully!
    echo.
)

echo Starting Flask API server...
echo The API will be available at: http://localhost:5000
echo.
echo Press Ctrl+C to stop the server
echo.

python app.py

pause
