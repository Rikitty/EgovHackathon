import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

async function readJson(response: Response): Promise<Record<string, unknown>> {
  const text = await response.text();
  if (!text.trim()) return {};
  try {
    const value = JSON.parse(text);
    return value && typeof value === "object"
      ? value as Record<string, unknown>
      : {};
  } catch {
    return {};
  }
}

function nestedValue(
  source: Record<string, unknown>,
  key: string,
): unknown {
  if (source[key] !== undefined) return source[key];
  const data = source.data;
  if (data && typeof data === "object") {
    return (data as Record<string, unknown>)[key];
  }
  return undefined;
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  try {
    const authorization = request.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!authorization.startsWith("Bearer ") ||
      !supabaseUrl ||
      !anonKey ||
      !serviceRoleKey) {
      return jsonResponse({ error: "Sign in before using eGovPH." }, 401);
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { persistSession: false },
    });
    const { data: authData, error: authError } =
      await userClient.auth.getUser();
    if (authError || !authData.user) {
      return jsonResponse({ error: "Your session has expired. Sign in again." }, 401);
    }

    const payload = await request.json() as Record<string, unknown>;
    const exchangeCode = String(payload.exchange_code ?? "").trim();
    if (!exchangeCode || exchangeCode.length > 2048) {
      return jsonResponse(
        { error: "Enter a valid one-time code from eGovPH." },
        400,
      );
    }

    const baseUrl = (
      Deno.env.get("EGOV_SSO_BASE_URL") ??
        "https://stg-superapp-sso.oueg.info"
    ).replace(/\/$/, "");
    const partnerCode = Deno.env.get("EGOV_SSO_PARTNER_CODE")?.trim();
    const partnerSecret = Deno.env.get("EGOV_SSO_PARTNER_SECRET")?.trim();
    if (!partnerCode || !partnerSecret) {
      return jsonResponse(
        { error: "eGovPH sign-in is not configured on the server." },
        503,
      );
    }

    const tokenRequest = new FormData();
    tokenRequest.set("exchange_code", exchangeCode);
    tokenRequest.set("scope", "SSO_AUTHENTICATION");
    tokenRequest.set("partner_code", partnerCode);
    tokenRequest.set("partner_secret", partnerSecret);

    const tokenResponse = await fetch(`${baseUrl}/api/token`, {
      method: "POST",
      headers: { "Accept": "application/json" },
      body: tokenRequest,
    });
    const tokenBody = await readJson(tokenResponse);
    const accessToken = nestedValue(tokenBody, "access_token");
    if (!tokenResponse.ok || typeof accessToken !== "string" || !accessToken) {
      const status = tokenResponse.status === 422 ? 400 : 502;
      return jsonResponse({
        error: tokenResponse.status === 422
          ? "The one-time code is invalid, expired, or already used."
          : "eGovPH sign-in is temporarily unavailable.",
      }, status);
    }

    const profileResponse = await fetch(
      `${baseUrl}/api/partner/sso_authentication`,
      {
        method: "POST",
        headers: {
          "Accept": "application/json",
          "Authorization": `Bearer ${accessToken}`,
        },
      },
    );
    const profileBody = await readJson(profileResponse);
    if (!profileResponse.ok) {
      return jsonResponse(
        { error: "eGovPH account verification could not be completed." },
        502,
      );
    }

    const profile =
      profileBody.data && typeof profileBody.data === "object"
        ? profileBody.data
        : profileBody;
    const eGovProfile = profile as Record<string, unknown>;
    const firstName = String(
      eGovProfile.first_name ?? eGovProfile.firstName ?? "",
    ).trim();
    const lastName = String(
      eGovProfile.last_name ?? eGovProfile.lastName ?? "",
    ).trim();
    const fullName = String(
      eGovProfile.full_name ??
        eGovProfile.name ??
        `${firstName} ${lastName}`,
    ).trim();
    const verifiedProfile = {
      id: authData.user.id,
      email: authData.user.email ?? String(eGovProfile.email ?? ""),
      first_name: firstName || null,
      last_name: lastName || null,
      full_name: fullName || null,
      egov_verified: true,
      egov_verified_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    };

    const admin = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false },
    });
    const { error: profileError } = await admin
      .from("profiles")
      .upsert(verifiedProfile, { onConflict: "id" });
    if (profileError) {
      return jsonResponse(
        { error: "Your verified profile could not be saved." },
        500,
      );
    }

    return jsonResponse({ authenticated: true, profile: verifiedProfile });
  } catch {
    return jsonResponse(
      { error: "eGovPH sign-in could not be completed." },
      500,
    );
  }
});
