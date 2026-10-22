import { getSupabaseConfig } from "@/lib/supabase/config";

export const dynamic = "force-dynamic";

export async function GET() {
  try {
    const { url, key } = getSupabaseConfig();
    // Auth health accepts publishable keys without reading application data.
    const response = await fetch(`${url}/auth/v1/health`, {
      headers: { apikey: key },
      cache: "no-store",
      signal: AbortSignal.timeout(5000),
    });
    if (!response.ok) throw new Error("Supabase unavailable");
    return Response.json({ status: "ok", supabase: "connected", environment: process.env.APP_ENV ?? "development" }, {
      headers: { "Cache-Control": "no-store" },
    });
  } catch {
    return Response.json({ status: "unavailable", supabase: "unavailable" }, {
      status: 503, headers: { "Cache-Control": "no-store" },
    });
  }
}
