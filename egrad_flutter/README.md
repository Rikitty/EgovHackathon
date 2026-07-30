# eGrad Flutter

Flutter conversion of the original `egrad.html` eGovPH/eGrad hackathon
prototype.

## Run

```sh
flutter pub get
flutter run --dart-define-from-file=.env.json
```

The app targets Android and Web. Android internet permission is already enabled.
The web build may require a backend proxy if the eGov endpoint does not allow
browser CORS requests.

## Anonymous CV PDF storage

CV PDFs are uploaded to the private Supabase bucket `cv-pdfs` before AI review.
Run `supabase/migrations/20260730_create_cv_storage.sql` once in the Supabase
SQL Editor. The policy permits unauthenticated users to upload PDF files up to
5 MB, but does not permit public listing, reading, overwriting, or deletion.

The Supabase URL and publishable client key are configured through
`SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`. A publishable key is intentionally
safe for a public web or mobile client; never put a secret or service-role key
in this app.

## eGov and AI integration map

All eGov HTTP calls are isolated in:

`lib/services/egov_api_service.dart`

The API Hub collects credentials at runtime. No access code, bearer token,
partner secret, or API key is committed to this project.

Copy `.env.example.json` to `.env.json` for local credentials. The real
`.env.json` is ignored by Git. VS Code's included launch configuration passes
this file automatically.

### Intended real eGov AI call

`EgovEndpoint.aiJobMatch` sends a POST request to:

`/api/v1/egov/integration/ai_assistant/generate`

with this logical payload:

```json
{
  "prompt": "Generate job matching recommendations from the uploaded CV content.",
  "cv": "<CV text>",
  "mode": "job_matching",
  "options": {"result_type": "job_match"}
}
```

This needs a working eGov base URL and valid bearer/hackathon token.

### Live AI features

- CV review and skill extraction use the eGov AI Assistant.
- Every displayed job-match score and reason comes from the eGov AI response.
- Contract clause findings use a separate live eGov AI Assistant request.

The app automatically exchanges the access code for a short-lived bearer token.
For production, this exchange and all long-lived credentials should be moved to
a trusted backend because compiled mobile applications cannot keep secrets.
