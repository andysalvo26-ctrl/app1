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

  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405, headers: corsHeaders });
  }

  try {
    const body = await req.json();
    const sessionId = body.session_id;
    const preferences = body.preferences;

    if (!isValidUuid(sessionId)) {
      return json({ error: "Invalid session_id" }, 400);
    }

    if (!preferences) {
      return json({ error: "Invalid preferences" }, 400);
    }

    const timeOfDay = sanitizeTimeOfDay(preferences.time_of_day);
    const constraint = sanitizeConstraint(preferences.constraint);
    const reminders = Boolean(preferences.reminders);

    await supabase.from("users").upsert({ session_id: sessionId });

    const { data, error } = await supabase
      .from("preferences")
      .upsert({
        session_id: sessionId,
        time_of_day: timeOfDay,
        activity_constraint: constraint,
        reminders,
        updated_at: new Date().toISOString(),
      })
      .select("time_of_day, activity_constraint, reminders")
      .maybeSingle();

    if (error) {
      return json({ error: "Failed to save" }, 500);
    }

    return json({
      time_of_day: data?.time_of_day ?? timeOfDay,
      constraint: data?.activity_constraint ?? constraint,
      reminders: data?.reminders ?? reminders,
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

function sanitizeTimeOfDay(value: string) {
  const normalized = String(value ?? "").toUpperCase();
  if (["AM", "PM", "ANY"].includes(normalized)) {
    return normalized === "ANY" ? "Any" : normalized;
  }
  return "Any";
}

function sanitizeConstraint(value: string) {
  const normalized = String(value ?? "").toLowerCase();
  if (["low effort", "no exercise", "quiet only"].includes(normalized)) {
    return normalized;
  }
  return "low effort";
}
