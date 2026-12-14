import mlflow
mlflow.set_tracking_uri("http://127.0.0.1:5000")
mlflow.set_experiment("llm-research")
with mlflow.start_run():
    mlflow.log_param("model", "my-model")
    mlflow.log_param("learning_rate", 2e-5)
    mlflow.log_metric("loss", 0.42)
