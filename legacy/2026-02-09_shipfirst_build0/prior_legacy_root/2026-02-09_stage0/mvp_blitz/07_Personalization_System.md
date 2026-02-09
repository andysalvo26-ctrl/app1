# Personalization System (MVP)

## Goal
Personalize guidance using explicit preferences and recent check‑ins only.

## Inputs
- Preferences: time of day, constraints, reminder toggle.
- Recent check‑in history (last 7 days).
- Optional text themes from the fixed classifier labels only.

## Rules (Deterministic)
- If user prefers low effort, prioritize low‑effort templates.
- If "no exercise" is set, exclude movement‑related templates.
- If reminders are off, do not show notification prompts.
- If Low_Recovery appears 3 or more days in the last 7, emphasize recovery items.

## Guardrails
- No clinical inference or diagnosis.
- No personalization based on sensitive attributes.
- No cross‑user modeling or social comparisons.
- If inputs are missing or invalid, fall back to default ranking.

## Data Storage
- Store preferences and recent check‑ins in Supabase with RLS.
- Store only the minimum data needed to compute the rules above.
