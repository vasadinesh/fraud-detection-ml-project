# Fraud Detection ML Project

## Run the project

### 1. Backend

From the project root:

```powershell
.\.venv\Scripts\Activate.ps1
python -m uvicorn backend.app.main:app --host 0.0.0.0 --port 8000
```

### 2. Frontend

From the project root in a second terminal:

```powershell
cd frontend
npm install
npm run dev -- --host 0.0.0.0 --port 5173
```

Then open:

- Frontend: http://localhost:5173
- Backend API: http://localhost:8000
- API docs: http://localhost:8000/docs

## Notes

- Alerts are stored in SQLite at `fraud_detection.db` and persist across backend restarts.
- Transaction history and alerts are kept separate: deleting a transaction removes that prediction record, but saved alert history remains as a security audit trail unless the alert itself is deleted.
- The unread alert badge is loaded from the backend unread-count endpoint and updates as alerts are created, marked as read, or deleted.

## Container images

The GitHub Actions workflow builds both application images on pull requests. After the CI checks pass, pushes to `main` and manual runs started from `main` publish these Docker Hub images with both `latest` and commit-SHA tags:

- `vasadinesh/predict` (backend)
- `vasadinesh/predict-frontend` (frontend)

Add `DOCKERHUB_USERNAME` (`vasadinesh`) and `DOCKERHUB_TOKEN` (a Docker Hub access token with write permission) as repository Actions secrets. Create the `predict` and `predict-frontend` repositories in that Docker Hub account and choose their visibility there. The container dependencies are pinned in `requirements-container.txt`; update that lock when dependencies change.

To run the published images manually, copy `.env.example` to `.env` and optionally select an `IMAGE_TAG` and `APP_PORT`. Then run:

```sh
docker login
docker compose pull
docker compose up -d
```

The frontend is bound to `127.0.0.1:8080` by default, the backend is internal to the Compose network, and SQLite data persists in the `fraud_data` volume. The API has no authentication; keep it private or place it behind an authenticated HTTPS reverse proxy before allowing public access. This workflow publishes images only and does not SSH to or deploy on a server.
