uv run mlflow server \
  --host 127.0.0.1 \
  --port 5000 \
  --backend-store-uri sqlite:///mlflow.db

echo "Open http://127.0.0.1:5000 on your browser."
