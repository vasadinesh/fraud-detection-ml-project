# Fraud Detection ML Project

## Run locally

Use Python 3.11 to match the API container, then install the backend dependencies from the repository root:

```powershell
python -m pip install -r requirements.txt
python -m uvicorn backend.app.main:app --host 0.0.0.0 --port 8000
```

In another terminal:

```powershell
cd frontend
npm ci
npm run dev -- --host 0.0.0.0 --port 5173
```

The frontend defaults to `http://localhost:8000` for the API. Set `VITE_API_BASE_URL` when using a different API URL. Set `FRONTEND_ORIGIN` on the backend when serving the frontend from a different origin.

## Run the full Docker stack

Copy `.env.example` to `.env`, then set non-empty random values for `GRAFANA_ADMIN_PASSWORD` and `PROMETHEUS_TOKEN`. Keep `.env` private; it is ignored by Git.

```powershell
docker compose up --build
```

Open the frontend at <http://localhost:5173>, the API at <http://localhost:10000>, the API docs at <http://localhost:10000/docs>, and Grafana at <http://localhost:3000>. Sign in to Grafana with the username and password in `.env`. Prometheus is available locally at <http://localhost:9090>; it is private in the Render deployment. Prometheus scrapes `/metrics` using the bearer token shared with the API.

The Grafana `Fraud Detection API` dashboard is provisioned automatically with request rate, 5xx rate, and p95 request latency panels. The API health check at `/health` verifies database connectivity.

## Deploy the Blueprint to Render

This repository includes `render.yaml` for the API, static frontend, private Prometheus service, and Grafana. To deploy:

1. Push this repository to GitHub and connect it to Render.
2. In Render, create a **Blueprint** from the repository and review the services and environment values in `render.yaml`.
3. Apply the Blueprint. Render generates the Grafana admin password and Prometheus bearer token; the services pass the token through Render environment references, not source files.
4. Wait for the API (`/health`), frontend, Prometheus, and Grafana services to finish deploying. Open the frontend and Grafana URLs shown in the Render dashboard.
5. Retrieve the generated `GF_SECURITY_ADMIN_PASSWORD` from the Grafana service's environment settings to sign in. Prometheus is reachable by the other services over Render's private network and is not published as a public service.

The Blueprint uses paid always-on compute and persistent disks for the SQLite database, Prometheus TSDB, and Grafana state. Render free services do not provide the persistence/availability required by this stack. The API uses one SQLite-backed instance; keep it at one instance unless the database is migrated to a shared database. Prometheus retains 15 days of metrics by default; adjust retention and disk size for your traffic. The Blueprint prepares deployment configuration only; it does not create Render resources.

## Data behavior

- Alerts are stored separately from transaction history. Deleting a transaction removes its prediction record, while saved alert history remains unless the alert itself is deleted.
- The unread alert badge uses the backend unread-count endpoint and updates when alerts are created, read, or deleted.
