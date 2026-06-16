# Hindi Voice Assistant — Deployment & QA

## Prerequisites

- Firebase CLI (`npm install -g firebase-tools`)
- Flutter SDK 3.10+
- Node.js 20 (Cloud Functions runtime)
- Google Cloud project `dairy-entry-app` with Blaze plan (for Cloud Functions)

## 1. Enable APIs

In Google Cloud Console for `dairy-entry-app`:

- Cloud Functions API
- Cloud Firestore API
- Secret Manager API
- Generative Language API (Gemini)

## 2. Configure Gemini secret

```bash
cd /path/to/Dairy_App
firebase login
firebase use dairy-entry-app
firebase functions:secrets:set GEMINI_API_KEY
```

Paste your Gemini API key when prompted.

## 3. Deploy Cloud Function

```bash
cd functions
npm install
npm run build
npm test
cd ..
firebase deploy --only functions:processVoiceCommand
```

Region: `asia-south1` (matches Flutter `FirebaseFunctions.instanceFor(region: 'asia-south1')`).

## 4. Deploy Firestore rules (unchanged)

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

## 5. Flutter app

```bash
flutter pub get
flutter gen-l10n
flutter test
flutter build apk
```

### Android permissions

`RECORD_AUDIO` is already in `AndroidManifest.xml`.

### iOS (when added)

Add to `Info.plist`:

- `NSSpeechRecognitionUsageDescription`
- `NSMicrophoneUsageDescription`

## 6. Security checklist

- Gemini API key **only** in Cloud Functions secrets — never in Flutter
- Callable requires Firebase Auth (`request.auth.uid`)
- Rate limit: 30 commands / user / hour (`users/{uid}/voice_rate_limits/hourly`)
- Voice audit logs: `users/{uid}/voice_command_logs`
- Enable **Firebase App Check** before production traffic

## 7. Manual Hindi QA checklist

| # | Command (Hindi) | Expected |
|---|-----------------|----------|
| 1 | रमेश को सुबह 2 लीटर दूध दिया | Delivery saved + TTS confirmation |
| 2 | शाम customer with morning command | SHIFT_MISMATCH error |
| 3 | मोहन को दोनों टाइम 2 लीटर | BOTH_SHIFT_NOT_SUPPORTED error |
| 4 | Ambiguous name (two Suresh) | Customer picker sheet |
| 5 | रमेश का बिल बताओ | Bill amount spoken (needs `rate_per_litre` on customer) |
| 6 | किसका भुगतान बाकी है | Lists debtors |
| 7 | आज कुल कितना दूध गया | Today summary |
| 8 | इस महीने कितना दूध बिका | Monthly summary |
| 9 | Airplane mode | Hindi network error, no crash |

## 8. Monitoring

```bash
firebase functions:log --only processVoiceCommand
```

Inspect `voice_command_logs` in Firestore for per-user audit trail.

## 9. Scalability notes

- Uses `gemini-2.0-flash` for low latency
- Customer list loaded per request (fine up to ~500 customers)
- Consider App Check + Cloud Monitoring alerts on function error rate
