# Research Engine (MVP)

## Purpose
Update internal guidance rankings using reputable research, while keeping research fully upstream of user‑facing advice.

## Trust Boundaries
- Research runs are system‑initiated only.
- User text is never used to form research queries.
- Only backend services can access research tools and model APIs.

## Frozen vs Dynamic (V1)
Frozen:
- State model and tag rules.
- Guidance template text.
- Safety language and UI copy.

Dynamic:
- Evidence annotations for templates.
- Risk flags and ranking weights.
- Approved guidance snapshots and change logs.

## Allowed Sources
- NIH, NIMH, WHO, CDC, NHS.
- NICE and other recognized clinical guidelines.
- Systematic reviews and meta‑analyses in peer‑reviewed journals.
- No blogs, forums, or non‑reviewed sources.

## Research Cadence
- Weekly scheduled runs for broad updates.
- On‑demand runs for specific topics (admin only).

## Model Risk Controls
- System prompts are fixed and versioned.
- Temperature set to 0 for extraction and summarization.
- Outputs must include citations tied to source documents.
- If citations are missing or insufficient, discard the output.

## Validation Steps
- Source whitelist enforcement.
- Minimum of two independent sources per claim.
- If evidence conflicts, mark as uncertain and lower ranking.
- Generate a human‑readable review summary for approval.

## Output Artifacts
- research_summary.md (short synthesis, internal only).
- evidence_table.json (template_id -> evidence strength, risk notes).
- change_log.json (what changed, why, sources).

## Failure Modes
- If research fails, use the last approved snapshot.
- If validation fails, publish no changes.
