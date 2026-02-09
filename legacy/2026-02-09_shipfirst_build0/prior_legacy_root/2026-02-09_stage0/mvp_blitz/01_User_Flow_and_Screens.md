# User Flow and Screens (MVP)

## Experience Principles
- Calm first impression.
- No performance pressure, no gamification, no streaks.
- Clarity over cleverness.
- Guidance is a suggestion, not an instruction.

## Flow Overview
1. Welcome
2. Check‑in
3. State Summary
4. Next‑Step Guidance
5. Preferences (optional)

## Screen 1: Welcome
First 5 seconds:
- Full‑screen, quiet layout with generous spacing.
- One line of intent, one line of reassurance.

Copy:
- Title: "How are you today?"
- Subtitle: "A short check‑in for simple, practical guidance."
- CTA: "Start"

## Screen 2: Check‑in
- Short quiz defined in 02_Checkin_Questions.md.
- One question per screen for pacing.
- Subtle progress indicator: “Question 2 of 6” (text only, no bar).
- Optional text prompt at the end.

Microcopy:
- For hesitation: "Take your time. There’s no right answer."
- For pause >10s: show a small nudge, then disappear.

CTA:
- "See my next steps"

## Screen 3: State Summary
- Two short lines max.
- Descriptive, not interpretive.
- Example: "Low energy today. Some pressure present."
- Footer: "This is not medical advice."

CTA:
- "Show next steps"

## Screen 4: Next‑Step Guidance
- Exactly 3 items.
- Each item: 1 sentence + optional 1‑line tip.
- Visual separation between “suggestion” and “instruction”:
  - Use soft label: "You could try"
  - Use lighter text for tips

Buttons:
- "Do now" (opens a simple timer)
- "Save for later"

## Screen 5: Preferences (Optional)
- Time of day: AM | PM | Any
- Activity constraints: "low effort" | "no exercise" | "quiet only"
- Reminders: On | Off

## Empty and Edge States
- First launch: Welcome screen only, no empty lists.
- No data yet: Show a neutral prompt to check in.
- Network delay: Show “Just a moment” with a quiet spinner.
- Offline fallback: “Using your last saved guidance.”
- Research update pending: Do not surface to users.

## Motion & Transitions
- Use 150–250ms fades and gentle vertical shifts (4–8px).
- Transitions should reduce cognitive load, not add spectacle.
- Avoid bouncing, overshoot, or celebratory effects.

## Non‑UI Behaviors
- Create an anonymous, device‑bound user identity on first launch with no UI.
- Cache the last approved guidance snapshot for offline use.
- If backend is unreachable, show cached guidance without new synthesis.
