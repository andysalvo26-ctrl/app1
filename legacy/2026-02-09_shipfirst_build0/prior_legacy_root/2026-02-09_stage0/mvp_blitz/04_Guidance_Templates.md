# Guidance Templates (MVP)

## Goal
Return exactly three low‑risk suggestions that feel optional and achievable.

## Template Library (Fixed in V1)
- AR1: "Take 60 seconds for a slow breath cycle: inhale 4, exhale 6."
- AR2: "Do a 2‑minute body scan to reduce tension."
- FR1: "Shrink the next task to the first 2 minutes."
- FR2: "Clear one small surface to reduce visual noise."
- MA1: "Pick one thing that would make today feel 10% better. Do the first step."
- MA2: "Set a 10‑minute timer and start, then stop when it ends."
- CN1: "Send a short check‑in message to someone you trust."
- CN2: "Take a 5‑minute walk where you can see other people."
- RS1: "If energy is low, take a short break without screens."
- RS2: "If sleep was poor, keep plans light and choose one priority."

## Selection Rules (Deterministic)
- Always include 1 low‑effort item.
- Do not include more than 1 item that requires social interaction.
- If Low_Recovery, include a recovery item.
- If High_Pressure, include an arousal regulation item.
- If Low_Focus, include a friction reduction item.

## Presentation Guidance
- Preface with "You could try" in light text.
- Tips are optional and visually lighter.
- Avoid commanding verbs in the UI surface.

## Guardrails
- No clinical terms, diagnoses, or treatment language.
- No promises about outcomes.
- No mention of research, AI, or internal models.
- If uncertainty is high, prefer the least intrusive item.
- Footer disclaimer: "If you want clinical support, reach out to a professional."

## Failure Modes
- If template selection fails, serve a fixed default set: AR1, FR1, RS1.
