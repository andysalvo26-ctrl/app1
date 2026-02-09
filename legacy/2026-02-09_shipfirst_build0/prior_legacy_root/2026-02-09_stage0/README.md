# Baseline MVP

A calm, non-clinical wellness check-in that returns simple next steps. This repo contains:
- iOS SwiftUI app in `ios/Baseline`
- Supabase schema + Edge Functions in `supabase/`

## 1) Supabase setup

### Prerequisites
- Supabase CLI installed
- Access to the Supabase project for `https://kfuilndpvlajsycardtm.supabase.co`

### Link the project
```bash
supabase link --project-ref <your-project-ref>
```

### Set secrets (server-side only)
```bash
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
supabase secrets set OPENAI_API_KEY=YOUR_OPENAI_KEY
```

### Apply database migrations
```bash
supabase db push
```

### Deploy Edge Functions
```bash
supabase functions deploy get_guidance
supabase functions deploy save_preferences
supabase functions deploy get_preferences
supabase functions deploy health_check
```

## 2) iOS app setup

### Open the project
Open `ios/Baseline/Baseline.xcodeproj` in Xcode.

### Configure Supabase keys
Edit `ios/Baseline/Baseline/AppConfig.swift` if needed. Defaults are:
- `SUPABASE_URL = https://kfuilndpvlajsycardtm.supabase.co`
- `SUPABASE_ANON_KEY = sb_publishable_H28ktZD6dcMsqOM5UM1VtA_96C4V5nF`

### Run in Simulator
Select an iPhone simulator and press Run.

## 3) Test Edge Functions with curl

Set these env vars for convenience:
```bash
export SUPABASE_URL="https://kfuilndpvlajsycardtm.supabase.co"
export SUPABASE_ANON_KEY="sb_publishable_H28ktZD6dcMsqOM5UM1VtA_96C4V5nF"
```

### health_check
```bash
curl -s "$SUPABASE_URL/functions/v1/health_check"   -H "Authorization: Bearer $SUPABASE_ANON_KEY"   -H "apikey: $SUPABASE_ANON_KEY"
```

### get_guidance
```bash
curl -s "$SUPABASE_URL/functions/v1/get_guidance"   -H "Authorization: Bearer $SUPABASE_ANON_KEY"   -H "apikey: $SUPABASE_ANON_KEY"   -H "Content-Type: application/json"   -d '{
    "session_id": "11111111-1111-1111-1111-111111111111",
    "checkin": {
      "energy_level": "low",
      "mood_stability": "somewhat",
      "pressure_level": "high",
      "focus_clarity": "scattered",
      "social_connection": "somewhat",
      "sleep_quality": "poor",
      "user_note": ""
    }
  }'
```

### save_preferences
```bash
curl -s "$SUPABASE_URL/functions/v1/save_preferences"   -H "Authorization: Bearer $SUPABASE_ANON_KEY"   -H "apikey: $SUPABASE_ANON_KEY"   -H "Content-Type: application/json"   -d '{
    "session_id": "11111111-1111-1111-1111-111111111111",
    "preferences": {
      "time_of_day": "Any",
      "constraint": "low effort",
      "reminders": false
    }
  }'
```

### get_preferences
```bash
curl -s "$SUPABASE_URL/functions/v1/get_preferences"   -H "Authorization: Bearer $SUPABASE_ANON_KEY"   -H "apikey: $SUPABASE_ANON_KEY"   -H "Content-Type: application/json"   -d '{
    "session_id": "11111111-1111-1111-1111-111111111111"
  }'
```

## Notes
- The iOS app never ships the service role key or OpenAI key.
- All guidance remains bounded by the fixed template library.
- Research updates only change ranking weights and risk flags.

## App Icon Placeholder
The AppIcon set now uses simple, solid-color placeholder PNGs (including a required 1024x1024 entry).
To swap in a real icon later, replace the PNGs inside
`ios/Baseline/Baseline/Assets.xcassets/AppIcon.appiconset`
with properly sized images and keep `Contents.json` intact.
