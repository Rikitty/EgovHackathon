# eGrad Supabase setup

The app uses Supabase Auth for email verification and a user-created PIN.
The `egov-sso` Edge Function then links the authenticated account to a
verified eGovPH identity without exposing the partner secret to Flutter.

Set these production secrets in the Supabase project:

```powershell
supabase secrets set EGOV_SSO_BASE_URL=https://stg-superapp-sso.oueg.info
supabase secrets set EGOV_SSO_PARTNER_CODE=your-partner-code
supabase secrets set EGOV_SSO_PARTNER_SECRET=your-partner-secret
```

Then deploy:

```powershell
supabase functions deploy egov-sso
```

The function requires a valid Supabase user JWT. It accepts only an eGovPH
one-time exchange code, keeps both partner credentials server-side, stores the
verified identity against that user's profile, and never returns the eGovPH
access token to Flutter.

Apply the migrations to create private profiles and per-user CV policies:

```powershell
supabase db push
```
