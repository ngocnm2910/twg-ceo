# Network Error Troubleshooting

If frontend shows:

```text
Network Error
```

it usually means the browser cannot reach the backend API.

## Checklist

### 1. Run backend first

Open backend solution in Visual Studio 2022 and run `TWG.Api`.

Swagger should open:

```text
http://localhost:5197/swagger
```

### 2. Check frontend API URL

Create frontend `.env` file:

```text
VITE_API_BASE_URL=http://localhost:5197/api
```

Then restart frontend:

```bash
npm run dev
```

### 3. Test API directly

Open this URL in browser:

```text
http://localhost:5197/api/hospital-dashboard/executive?fromDate=2026-03-01&toDate=2026-03-31&department=ALL
```

If this does not return JSON, frontend cannot work.

### 4. Check CORS

Backend `appsettings.json` should contain:

```json
"Cors": {
  "AllowedOrigins": [
    "http://localhost:5173",
    "http://127.0.0.1:5173"
  ]
}
```

### 5. Port mismatch

If backend runs on a different port, update:

```text
Frontend/.env
```

Example:

```text
VITE_API_BASE_URL=http://localhost:5000/api
```
