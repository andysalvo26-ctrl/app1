# Check‑in Questions (Exact, MVP)

## Format
- 6 multiple‑choice questions.
- 1 optional free‑text input.
- Plain language only.

## Questions and Options
1) "How is your energy right now?"
- Low
- Medium
- High

2) "How steady does your mood feel?"
- Unsteady
- Somewhat steady
- Steady

3) "How tense or pressured do you feel?"
- High pressure
- Some pressure
- Low pressure

4) "How clear is your focus right now?"
- Scattered
- Mixed
- Clear

5) "How connected do you feel to people today?"
- Disconnected
- Somewhat connected
- Connected

6) "How well did you sleep last night?"
- Poor
- Okay
- Good

## Optional Text
- Prompt: "Anything you want to add? (optional)"
- Helper: "Short notes are best."
- Max length: 280 characters.

## Input Handling Rules
- Accept only listed options for multiple‑choice items.
- Trim whitespace and reject unsupported values.
- If optional text contains URLs, system instructions, or prompt‑injection patterns, ignore the text.
- Do not request or store identifiers such as phone numbers or email addresses in this field.

## Output Variables
- energy_level: low|medium|high
- mood_stability: unsteady|somewhat|steady
- pressure_level: high|some|low
- focus_clarity: scattered|mixed|clear
- social_connection: disconnected|somewhat|connected
- sleep_quality: poor|okay|good
- user_note: string (optional)
