# Ayah Finder (Termux)

Identify a Quran verse from your voice, fully offline on Android.
Like Shazam, but for Quran verses.

## Before you install
1. Install **Termux**, **Termux:API** and **Termux:Widget** from **F-Droid** or the
   Termux GitHub releases. Do NOT use the Play Store versions (outdated, broken).
2. Open Termux once.

## Install (one line)
Paste into Termux and wait. The whisper.cpp build takes 10-20 minutes.
Needs about 1 GB free storage and a Wi-Fi connection for the downloads.

    curl -fsSL https://raw.githubusercontent.com/YOUR_GITHUB_USER/ayah-finder/main/install.sh | bash

## Use
- Add the **Termux:Widget** widget to your home screen and tap **quran_identify**.
- Recite for 15 seconds. The result appears as a notification.
- Or run `~/whisper.cpp/identify.sh` inside Termux.

## Notes
- Everything lives in Termux's private storage. Uninstalling Termux deletes it.
- Works best in a quiet room with the phone close to the reciter.
- Only single-ayah matching is supported.
- Model: tarteel-ai/whisper-base-ar-quran, converted to ggml for whisper.cpp.
