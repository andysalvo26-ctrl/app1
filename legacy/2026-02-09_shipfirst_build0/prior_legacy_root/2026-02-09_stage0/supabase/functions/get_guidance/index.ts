import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders } from "../_shared/cors.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const supabase = createClient(supabaseUrl, serviceRoleKey, {
  auth: { persistSession: false },
});

const TEMPLATE_FALLBACK = ["AR1", "FR1", "RS1"];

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
    const checkin = body.checkin;

    if (!isValidUuid(sessionId)) {
      return json({ error: "Invalid session_id" }, 400);
    }

    if (!isValidCheckIn(checkin)) {
      return json({ error: "Invalid checkin" }, 400);
    }

    const safeNote = sanitizeNote(checkin.user_note ?? null);

    await supabase.from("users").upsert({ session_id: sessionId });

    const { data: preferences } = await supabase
      .from("preferences")
      .select("time_of_day, activity_constraint, reminders")
      .eq("session_id", sessionId)
      .maybeSingle();

    const { data: snapshot } = await supabase
      .from("guidance_snapshots")
      .select("version, weights, disabled_templates")
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();

    const { data: templates } = await supabase
      .from("guidance_templates")
      .select("id, category, text, low_effort, requires_social, movement, active")
      .eq("active", true);

    const stateTags = deriveTags(checkin);
    const summary = buildSummary(checkin, stateTags);

    const sustainedLowRecovery = await hasSustainedLowRecovery(sessionId);

    const guidance = selectGuidance({
      templates: templates ?? [],
      weights: snapshot?.weights ?? {},
      disabled: snapshot?.disabled_templates ?? [],
      tags: stateTags,
      preferences: preferences ?? null,
      sustainedLowRecovery,
    });

    const snapshotVersion = snapshot?.version ?? "v1";

    await supabase.from("checkins").insert({
      session_id: sessionId,
      energy_level: checkin.energy_level,
      mood_stability: checkin.mood_stability,
      pressure_level: checkin.pressure_level,
      focus_clarity: checkin.focus_clarity,
      social_connection: checkin.social_connection,
      sleep_quality: checkin.sleep_quality,
      user_note: safeNote,
      state_tags: stateTags,
      state_summary: summary,
      snapshot_version: snapshotVersion,
    });

    return json({
      snapshot_version: snapshotVersion,
      state_summary: summary,
      state_tags: stateTags,
      guidance,
      disclaimer: "If you want clinical support, reach out to a professional.",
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

function isValidCheckIn(checkin: any) {
  if (!checkin) return false;
  const allowed = {
    energy_level: ["low", "medium", "high"],
    mood_stability: ["unsteady", "somewhat", "steady"],
    pressure_level: ["high", "some", "low"],
    focus_clarity: ["scattered", "mixed", "clear"],
    social_connection: ["disconnected", "somewhat", "connected"],
    sleep_quality: ["poor", "okay", "good"],
  } as const;

  return Object.entries(allowed).every(([key, values]) =>
    typeof checkin[key] === "string" && values.includes(checkin[key])
  );
}

function sanitizeNote(note: string | null) {
  if (!note) return null;
  const text = note.trim().slice(0, 280);
  if (text.length === 0) return null;

  const lower = text.toLowerCase();
  const blocked = ["http://", "https://", "www.", "ignore previous", "system", "developer", "assistant", "prompt", "instruction"];
  if (blocked.some((term) => lower.includes(term))) return null;
  return text;
}

function deriveTags(checkin: any) {
  const tags: string[] = [];
  if (checkin.energy_level === "low") tags.push("Low_Energy");
  if (checkin.pressure_level === "high") tags.push("High_Pressure");
  if (checkin.focus_clarity === "scattered") tags.push("Low_Focus");
  if (checkin.social_connection === "disconnected") tags.push("Low_Connection");
  if (checkin.sleep_quality === "poor") tags.push("Low_Recovery");
  if (checkin.mood_stability === "steady" && checkin.pressure_level !== "high") tags.push("Stable_State");
  return tags;
}

function buildSummary(checkin: any, tags: string[]) {
  const lines: string[] = [];
  switch (checkin.energy_level) {
    case "low":
      lines.push("Low energy today.");
      break;
    case "medium":
      lines.push("Energy feels steady.");
      break;
    case "high":
      lines.push("Energy feels high.");
      break;
  }

  if (checkin.pressure_level === "high") {
    lines.push("Some pressure present.");
  } else if (checkin.focus_clarity === "scattered") {
    lines.push("Focus looks limited.");
  } else if (checkin.sleep_quality === "poor") {
    lines.push("Recovery looks low today.");
  } else if (checkin.mood_stability === "unsteady") {
    lines.push("Mood feels unsteady.");
  } else if (checkin.mood_stability === "steady") {
    lines.push("Mood feels steady.");
  }

  return lines.slice(0, 2);
}

async function hasSustainedLowRecovery(sessionId: string) {
  const since = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString();
  const { data } = await supabase
    .from("checkins")
    .select("state_tags")
    .eq("session_id", sessionId)
    .gte("created_at", since);

  if (!data) return false;
  const count = data.filter((row) => (row.state_tags ?? []).includes("Low_Recovery")).length;
  return count >= 3;
}

function selectGuidance({ templates, weights, disabled, tags, preferences, sustainedLowRecovery }: any) {
  const disabledSet = new Set(disabled || []);
  const constraint = (preferences?.activity_constraint || "").toLowerCase();
  const preferLowEffort = (preferences?.activity_constraint || "").toLowerCase() === "low effort";
  const excludeMovement = constraint === "no exercise";

  const pool = templates
    .filter((t: any) => !disabledSet.has(t.id))
    .filter((t: any) => !excludeMovement || !t.movement);

  const score = (t: any) => {
    const base = Number(weights?.[t.id] ?? 1);
    const lowEffortBoost = preferLowEffort && t.low_effort ? 0.2 : 0;
    return base + lowEffortBoost;
  };

  const sorted = (list: any[]) => list.slice().sort((a, b) => score(b) - score(a));

  const selected: any[] = [];
  let socialCount = 0;

  const requireRecovery = tags.includes("Low_Recovery") || sustainedLowRecovery;

  const requiredCategories: string[] = [];
  if (tags.includes("High_Pressure")) requiredCategories.push("Arousal Regulation");
  if (tags.includes("Low_Focus")) requiredCategories.push("Friction Reduction");
  if (requireRecovery) requiredCategories.push("Recovery Support");

  for (const category of requiredCategories) {
    const candidate = sorted(pool.filter((t: any) => t.category === category))
      .find((t: any) => !selected.includes(t) && !(socialCount >= 1 && t.requires_social));
    if (candidate) {
      selected.push(candidate);
      if (candidate.requires_social) socialCount += 1;
    }
  }

  if (!selected.some((t) => t.low_effort)) {
    const candidate = sorted(pool.filter((t: any) => t.low_effort))
      .find((t: any) => !selected.includes(t) && !(socialCount >= 1 && t.requires_social));
    if (candidate) {
      selected.push(candidate);
      if (candidate.requires_social) socialCount += 1;
    }
  }

  for (const candidate of sorted(pool)) {
    if (selected.length >= 3) break;
    if (selected.includes(candidate)) continue;
    if (socialCount >= 1 && candidate.requires_social) continue;
    selected.push(candidate);
    if (candidate.requires_social) socialCount += 1;
  }

  if (selected.length < 3) {
    for (const id of TEMPLATE_FALLBACK) {
      const candidate = pool.find((t: any) => t.id === id);
      if (candidate && !selected.includes(candidate)) {
        selected.push(candidate);
      }
      if (selected.length >= 3) break;
    }
  }

  return selected.slice(0, 3).map((t: any) => ({
    id: t.id,
    text: t.text,
    category: t.category,
    tip: null,
  }));
}
