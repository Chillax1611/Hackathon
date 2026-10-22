import { getSupabaseConfig } from "@/lib/supabase/config";

export const dynamic = "force-dynamic";

export async function GET() {
  try {
    const { url, key } = getSupabaseConfig();
    // The Data API root verifies connectivity without creating or exposing app data.
    const response = await fetch(`${url}/rest/v1/`, {
      headers: { apikey: key },
      cache: "no-store",
      signal: AbortSignal.timeout(5000),
    });
    if (!response.ok) throw new Error("Data API unavailable");
    return Response.json({ status: "ok", supabase: "connected", environment: process.env.APP_ENV ?? "development" }, {
      headers: { "Cache-Control": "no-store" },
    });
  } catch {
    return Response.json({ status: "unavailable", supabase: "unavailable" }, {
      status: 503, headers: { "Cache-Control": "no-store" },
    });
  }
}
