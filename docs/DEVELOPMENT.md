# MedsPlain Development Guide

## Build Order

1. Project skeleton and dependency injection
2. Domain models and error states
3. Vision OCR and image preprocessing
4. OCR review flow
5. Foundation Models structured generation
6. Instruction card UI and low-confidence safety states
7. SwiftData persistence and share sheet
8. Privacy manifest and documentation
9. Unit tests and accessibility polish

## Local Development

```bash
open MedsPlain.xcodeproj
```

Run on an Apple Intelligence-compatible simulator or device with iOS 26+.

## Testing

Run unit tests from Xcode or:

```bash
xcodebuild test -project MedsPlain.xcodeproj -scheme MedsPlain -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

## Manual QA Checklist

- [ ] Camera permission denied flow
- [ ] Photo import flow
- [ ] OCR failure and retry
- [ ] OCR text editing before analysis
- [ ] Successful instruction card generation
- [ ] Low-confidence pharmacist banner
- [ ] Save, search, delete saved cards
- [ ] Share sheet export
- [ ] Settings clear-all data
- [ ] Privacy intro on first launch
- [ ] VoiceOver labels on instruction card
- [ ] Dynamic Type at largest accessibility size

## AI Availability Testing

Use Xcode scheme environment overrides for Foundation Models availability states.

## Safety Review

Before shipping, verify the app never:

- Invents dosage details not present in reviewed text
- Claims a medicine is safe or appropriate
- Hides original label text from the user
- Sends label photos or text off-device
