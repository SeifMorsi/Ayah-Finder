# Ayah Finder (Android / Termux)

Identify a Quran verse from your voice, fully offline on your Android phone.
Like Shazam, but for Quran verses.

Recite for 15 seconds and get the surah and ayah as a notification.

## What you need
- An Android phone with about 1 GB of free storage
- Wi-Fi for the install (the model download is about 150 MB)
- About 20-30 minutes, mostly waiting for the build

## Install

**Step 1. Install three apps from F-Droid** (or the Termux GitHub releases page).
Do NOT use the Play Store versions: they are outdated and will not work.
- Termux
- Termux:API
- Termux:Widget

**Step 2. Open Termux once.**

**Step 3. Paste this one line into Termux and press Enter:**

    curl -fsSL https://raw.githubusercontent.com/SeifMorsi/Ayah-Finder/main/install.sh | bash

Allow the microphone popup if it appears.

**Step 4. Keep the phone charging with the screen on** while it installs. The
whisper.cpp build takes 10-20 minutes and the screen may look stuck. That is normal.

When it says "Installed", you are done.

## Use
1. Long-press your home screen, tap **Widgets**, find **Termux:Widget** and add it.
2. Tap **quran_identify** in the widget.
3. Recite for 15 seconds.
4. Pull down the notification shade to see the result.

If nothing happens when you tap the widget, go to Android Settings > Apps > Termux
and allow **Display over other apps**.

You can also run it inside Termux with `~/whisper.cpp/identify.sh`.

## Tips
- A quiet room and holding the phone close to the reciter gives much better results.
- Longer recitations (a full ayah) match better than a few words.
- Only single-ayah matching is supported.

## Troubleshooting
- **Install stopped with an error:** run the same install command again. Finished
  steps are skipped, so it picks up where it left off.
- **"Mirror problem" or package errors:** the installer switches to the main Termux
  server automatically. If it still fails, try again in a few minutes.
- **Build runs out of memory or Termux gets killed:** keep Termux open in the
  foreground, keep the screen on, and close other apps.
- **Still stuck:** open an Issue on this repo and paste the last 20 lines of output.

## Update
Run the install command again. It refreshes the scripts and keeps your existing build.

## Notes
- Everything lives in Termux's private storage. Uninstalling Termux deletes it all.
- Works offline after installation.

## Credits
- Speech recognition: [whisper.cpp](https://github.com/ggml-org/whisper.cpp)
- Model: [tarteel-ai/whisper-base-ar-quran](https://huggingface.co/tarteel-ai/whisper-base-ar-quran), converted to ggml format
- Fuzzy matching: [RapidFuzz](https://github.com/rapidfuzz/RapidFuzz)
