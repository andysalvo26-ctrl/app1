# Internal State Model (Non‑Clinical)

## Purpose
Convert check‑in inputs into a small set of non‑clinical state tags that drive safe, practical guidance.

## Frozen in V1
- State dimensions, tag rules, and summary phrasing are fixed in V1.
- Research updates must not change these elements.

## State Dimensions
- Energy (low|medium|high)
- Stability (unsteady|somewhat|steady)
- Pressure (high|some|low)
- Focus (scattered|mixed|clear)
- Connection (disconnected|somewhat|connected)
- Recovery (poor sleep -> low recovery; okay/good -> moderate/high)

## Derived State Tags
- Low_Energy
- High_Pressure
- Low_Focus
- Low_Connection
- Low_Recovery
- Stable_State

## Tag Rules (Deterministic)
- Low_Energy if energy_level == low
- High_Pressure if pressure_level == high
- Low_Focus if focus_clarity == scattered
- Low_Connection if social_connection == disconnected
- Low_Recovery if sleep_quality == poor
- Stable_State if mood_stability == steady and pressure_level != high

## Optional Text Theme Classifier (If Used)
- Fixed label set: overload, conflict, loneliness, low motivation, time pressure, rumination, none.
- Output must be one label from the set above.
- If confidence < 0.7, output is treated as none.
- If the classifier fails or returns an invalid label, ignore text.

## State Summary (UI)
- 1 to 2 sentences using fixed phrasing.
- Must be descriptive, not interpretive.
- Example: "Low energy today. Some pressure present."

## Guardrails
- No diagnostic or therapeutic language.
- No claims of causality ("because of X").
- No brain chemistry inference.
