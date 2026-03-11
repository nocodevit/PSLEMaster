# PSLEMaster

AI-powered PSLE study app for Singapore primary school students (P1-P6).

## Principles
- SwiftUI-first, MVVM + Swift Concurrency
- Protocol-based services for testability
- All AI calls via server-side Edge Functions (never expose API keys)

## Structure
- `Sources/PSLEMaster/Core/Models/` — Data models (Subject, Topic, Question, ExamTemplate, ALScore, Achievement, ReviewItem, SupportTicket)
- `Sources/PSLEMaster/Core/Services/` — Service protocols + mock implementations
- `Sources/PSLEMaster/Features/` — Feature modules (Onboarding, Learn, Exam, Dashboard, Achievements, Support)
- `Sources/PSLEMaster/Shared/` — Theme + reusable UI components
- `Tests/PSLEMasterTests/` — Unit tests (57 tests)

## Tech Stack
- Frontend: SwiftUI (iOS 17+ / macOS 14+)
- Backend: Supabase (Auth + PostgreSQL + Edge Functions + Realtime)
- AI: Claude API (Sonnet for grading, Opus for deep feedback)
- Payments: RevenueCat
- Push: Firebase Cloud Messaging
- Customer service: Self-built (floating button → Supabase → Edge Function + Claude → Resend email)

## Build & Test
```bash
swift build
swift test
```
