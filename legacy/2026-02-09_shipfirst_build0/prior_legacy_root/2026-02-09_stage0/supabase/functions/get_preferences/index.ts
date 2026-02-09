import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders } from "../_shared/cors.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const supabase = createClient(supabaseUrl, serviceRoleKey, {
  auth: { persistSession: false },
});

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST" && req.method !== "GET") {
    return new Response("Method not allowed", { status: 405, headers: corsHeaders });
  }

  try {
    const sessionId = req.method === "GET"
      ? new URL(req.url).searchParams.get("session_id")
      : (await req.json()).session_id;

    if (!sessionId || !isValidUuid(sessionId)) {
      return json({ error: "Invalid session_id" }, 400);
    }

    const { data } = await supabase
      .from("preferences")
      .select("time_of_day, activity_constraint, reminders")
      .eq("session_id", sessionId)
      .maybeSingle();

    if (!data) {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    return json({
      time_of_day: data.time_of_day,
      constraint: data.activity_constraint,
      reminders: data.reminders,
    });
  } catch (_err) {
    return json({ error: "Server error" }, 500);
  }
});

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function isValidUuid(value: string) {
  return /^[0-9a-fA-F-]{36}$/.test(value);
}
