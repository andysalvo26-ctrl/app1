# Backend and Supabase Architecture (MVP)

## High‑Level Architecture
- iOS SwiftUI app: thin client.
- Backend service: OpenAI access, research ingestion, synthesis, guidance selection.
- Supabase: auth, database, edge functions, logging.

## Trust Boundaries
- Client is untrusted and must never access model keys.
- Backend is the only component that calls models or research services.
- Supabase service role key is backend‑only and never shipped to clients.

## Core Services
- Guidance API: returns current guidance snapshot + personalized selection.
- Check‑in API: stores responses and returns state summary.
- Research Ingestion: scheduled jobs for research updates.
- Synthesis Worker: converts research into approved guidance snapshots.

## Supabase Tables (MVP)
- users
- preferences
- checkins
- guidance_snapshots
- guidance_templates
- research_runs
- audit_logs

## Edge Functions
- checkin_submit
- get_guidance
- update_preferences

## Security
- OpenAI keys stored in backend secrets only.
- Enforce Supabase Row Level Security on all tables.
- Rate limit by user and IP at the edge.
- Log events without storing model prompts or secrets.

## Availability
- Cache the latest approved guidance snapshot at the edge.
- If backend is unreachable, the app uses the cached snapshot.
