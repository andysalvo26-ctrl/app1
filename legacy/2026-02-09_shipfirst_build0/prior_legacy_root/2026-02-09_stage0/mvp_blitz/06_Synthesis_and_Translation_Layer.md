# Synthesis and Translation Layer (MVP)

## Purpose
Translate research updates into safe adjustments to guidance ranking without changing the user experience or clinical boundaries.

## Inputs
- evidence_table.json
- change_log.json
- fixed guidance templates

## Translation Rules
- Only adjust ranking and selection weights of existing templates.
- Must not create new templates or new user‑facing text.
- If evidence is uncertain, reduce ranking and mark low‑confidence.
- If evidence raises risk, disable the template pending review.

## Approval and Audit
- Automated checks generate a review report and a diff.
- A human reviewer must approve before publishing a snapshot.
- Each snapshot is versioned and signed for auditability.

## Guardrails
- No medical claims.
- No diagnostic language.
- No brain chemistry inference.
- No individualized treatment advice.

## Failure Modes
- If translation fails or outputs are invalid, keep the previous approved snapshot.
