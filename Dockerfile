FROM python:3.10-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements-container.txt .
RUN python -m pip install --no-cache-dir --only-binary :all: --upgrade pip==26.3 \
    && python -m pip install --no-cache-dir --only-binary :all: -r requirements-container.txt

COPY backend ./backend
COPY models/tuned_random_forest.pkl ./models/tuned_random_forest.pkl
COPY artifacts/fraud_scaler.pkl ./artifacts/fraud_scaler.pkl
COPY artifacts/threshold_evaluation.csv ./artifacts/threshold_evaluation.csv

RUN useradd --create-home --uid 10001 app \
    && mkdir -p /data \
    && chown -R app:app /app /data

USER app

EXPOSE 8000

CMD ["uvicorn", "backend.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
