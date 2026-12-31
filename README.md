# Field Test Evidence

A professional, government-grade Flutter application for capturing, analysing,
and securely logging field test evidence with a verifiable digital chain of
custody.

## Feature Summary

- **Officer Login** — badge-number authentication with clear validation and
  error states (`lib/presentation/screens/login`).
- **Dashboard** — live stats (total / today / positive), quick "New Evidence
  Capture" entry point, and a recent-activity feed.
- **Mandatory Test Kit Selection** — officers must choose a field test kit
  (narcotics, alcohol, explosives, biological, ballistics, documents) before
  they can proceed; the "Continue" button is disabled until a kit is picked.
- **Photo Capture or Upload** — camera or gallery, with defensive error
  handling for denied permissions / camera failures.
- **Placeholder AI Analysis** — a swappable `AiAnalysisService`
  (`lib/data/services/ai_analysis_service.dart`) simulates inference latency
  and returns **Positive / Negative / Inconclusive** with a confidence score.
  Replace the body of `analyze()` with a real model call (TFLite / REST) —
  the rest of the app needs no changes.
- **Evidence Record with SHA-256 Hash** — every captured image is hashed
  (`lib/data/services/hash_service.dart`) at the moment of analysis, binding
  the record to the exact bytes captured.
- **Integrity Badge** — every record and every history-list card shows a
  Verified / Compromised / Unknown integrity badge, with an on-demand
  "Re-verify Integrity Now" action on the detail screen.
- **Redesigned Searchable History** — full-text search (case number, kit,
  officer, hash fragment) plus quick filter chips for result type and kit
  category.
- **Clean Architecture** — `domain` (entities/enums, framework-free) →
  `data` (services/repositories, swappable implementations) →
  `presentation` (Provider-based state + screens/widgets). See structure below.
- **Smooth Transitions** — custom `SlideFadeRoute` / `ScaleFadeRoute` used
  throughout instead of default platform transitions.
- **Error Handling** — every async boundary (login, camera/gallery, analysis,
  save, load, integrity check) has a typed exception and a corresponding UI
  state (inline banners, full-screen `ErrorView` with retry, snackbars).
- **Professional Government Look** — navy/gold institutional palette, formal
  typography, badge/shield iconography — fits an SIH-style official field tool.

## Project Structure

```
lib/
  core/            # theme, routing/transitions, validators, shared widgets
  domain/          # entities (Officer, TestKit, EvidenceRecord) + enums
  data/            # services (Auth, AI analysis, SHA-256 hashing),
                    # repositories (in-memory, swappable for SQLite/API)
  presentation/
    providers/      # AuthProvider, CaptureProvider, EvidenceProvider
    screens/
      login/
      dashboard/
      capture/       # kit selection -> photo -> analysis -> summary (save)
      history/
    widgets/         # IntegrityBadge, ResultBadge, EvidenceCard, TestKitCard
  main.dart
```

## Getting Started

This archive contains only the Dart source + `pubspec.yaml` (no generated
platform folders). To run it:

```bash
# 1. Unzip, then from the project root:
flutter create --org com.gov.fieldtest .   # generates android/ios/etc. without touching lib/ or pubspec.yaml
flutter pub get
flutter run
```

## Demo Credentials

| Badge Number | Password |
|---|---|
| `IND-4471` | `1234` |
| `IND-2290` | `1234` |

## Swapping in a Real AI Model

Replace the body of `AiAnalysisService.analyze()` in
`lib/data/services/ai_analysis_service.dart` with your actual inference call
(TFLite interpreter, ONNX runtime, or a REST endpoint). The method's
signature (`Future<AiAnalysisOutcome> analyze({required String imagePath})`)
is the only contract the rest of the app depends on.

## Persistence

Evidence records are currently held in `InMemoryEvidenceRepository`
(`lib/data/repositories/evidence_repository.dart`). Implement the
`EvidenceRepository` interface against SQLite (e.g. via `drift` or `sqflite`)
or a backend API to persist across app restarts — no other file needs to change.
