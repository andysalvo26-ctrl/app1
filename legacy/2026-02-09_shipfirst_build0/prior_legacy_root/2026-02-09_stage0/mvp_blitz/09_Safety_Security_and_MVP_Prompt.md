# Safety, Security, and Final MVP Prompt

## Safety and Compliance Boundaries
- No diagnosis, no treatment, no clinical claims.
- No medication instructions.
- No claims of brain chemistry inference.
- Conservative language when evidence is uncertain.

## Model Behavior Rules
- Models operate only on backend‑controlled prompts.
- User input is treated as data, not instructions.
- If a model output violates guardrails, discard it and fall back to templates.
- No model‑generated text is shown directly to users in MVP.

## Abuse Prevention
- Rate limit check‑ins and guidance retrieval.
- Detect and ignore prompt‑injection patterns in optional text.
- Validate all inputs and log anomalies.

## Logging and Auditability
- Log every research run and synthesis version.
- Store version history of guidance snapshots.
- Track which snapshot served each user guidance response.

## Failure Handling
- If research services fail: use the last approved snapshot.
- If synthesis fails: hold the previous version.
- If model calls fail: return template guidance based on deterministic rules.

## ONE PROMPT TO GENERATE THE MVP
Use the following prompt to generate the MVP code. Do not add features beyond these documents.

```text
You are Codex. Build the MVP for a research-driven wellness app using the documents in /mvp_blitz as the single source of truth.

Requirements:
- iOS SwiftUI app (thin client) with screens and flow as specified in /mvp_blitz/01_User_Flow_and_Screens.md.
- Check-in questions exactly as in /mvp_blitz/02_Checkin_Questions.md.
- State model and tag rules exactly as in /mvp_blitz/03_State_Model.md.
- Guidance templates and selection rules exactly as in /mvp_blitz/04_Guidance_Templates.md.
- Backend services and Supabase schema as in /mvp_blitz/08_Backend_and_Supabase_Architecture.md.
- Research, synthesis, and translation constraints as in /mvp_blitz/05_Research_Engine.md and /mvp_blitz/06_Synthesis_and_Translation_Layer.md.
- Safety boundaries and failure handling as in /mvp_blitz/09_Safety_Security_and_MVP_Prompt.md.

Deliverables:
1) SwiftUI app with the specified screens and behavior.
2) Backend service with APIs for check-in, guidance retrieval, preferences, and research workflow stubs.
3) Supabase schema with tables and RLS policies.
4) Clear instructions to run locally.

Constraints:
- Do not add clinical features.
- Do not add extra screens or features.
- Keep user-facing language simple, calm, and human.
- Ensure the app works if research services are unavailable by falling back to the last approved guidance snapshot.
```
