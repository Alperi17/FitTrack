import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2.95.0";
import {
  geminiModel,
  geminiTimeoutMs,
  maxRequestsPerMinute,
  systemInstruction,
} from "./config.ts";
import {
  buildGeminiRequest,
  parseGeminiResponse,
  parsePayload,
} from "./handler.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};
const requestWindows = new Map<string, number[]>();

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const authHeader = request.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) {
    return json({ error: "authentication_required" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!supabaseUrl || !supabaseAnonKey) {
    return json({ error: "service_configuration_error" }, 503);
  }
  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const token = authHeader.slice("Bearer ".length);
  const { data: { user }, error: authError } = await supabase.auth.getUser(token);
  if (authError || !user) return json({ error: "invalid_session" }, 401);
  if (isRateLimited(user.id)) return json({ error: "rate_limit_exceeded" }, 429);

  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) return json({ error: "ai_not_configured" }, 503);

  let payload;
  try {
    payload = parsePayload(await request.json());
  } catch {
    return json({ error: "invalid_request" }, 400);
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), geminiTimeoutMs);
  try {
    for (let attempt = 1; attempt <= 2; attempt += 1) {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(geminiModel)}:generateContent`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "x-goog-api-key": apiKey,
          },
          body: JSON.stringify(buildGeminiRequest(payload, systemInstruction)),
          signal: controller.signal,
        },
      );
      if (response.status === 429) {
        return json({ error: "provider_rate_limited" }, 429);
      }
      if (!response.ok) {
        if (attempt === 1 && response.status >= 500) continue;
        console.error(JSON.stringify({
          event: "gemini_provider_error",
          provider_status: response.status,
        }));
        return json({ error: "provider_error" }, 502);
      }

      try {
        const coachResponse = parseGeminiResponse(
          await response.json(),
          payload.context,
        );
        return json({ ...coachResponse, model: geminiModel }, 200);
      } catch (error) {
        if (attempt === 1) continue;
        console.error(JSON.stringify({
          event: "gemini_invalid_response",
          error_type: error instanceof Error ? error.name : "unknown",
        }));
        return json({ error: "provider_invalid_response" }, 502);
      }
    }
    return json({ error: "provider_unavailable" }, 502);
  } catch (error) {
    if (error instanceof DOMException && error.name === "AbortError") {
      return json({ error: "provider_timeout" }, 504);
    }
    console.error(JSON.stringify({
      event: "gemini_response_error",
      error_type: error instanceof Error ? error.name : "unknown",
    }));
    return json({ error: "provider_error" }, 502);
  } finally {
    clearTimeout(timeout);
  }
});

function isRateLimited(userId: string): boolean {
  const now = Date.now();
  const windowStart = now - 60_000;
  const recent = (requestWindows.get(userId) ?? [])
    .filter((timestamp) => timestamp >= windowStart);
  if (recent.length >= maxRequestsPerMinute) return true;
  recent.push(now);
  requestWindows.set(userId, recent);
  return false;
}

function json(body: Record<string, unknown>, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
