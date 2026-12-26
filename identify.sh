#!/data/data/com.termux/files/usr/bin/bash
# Ayah Finder - record, transcribe, match. Works from any folder.
cd "$(dirname "$(readlink -f "$0")")"

termux-microphone-record -q
sleep 1
rm -f mic_raw.wav mic16.wav mic_result.txt result.txt

echo "Get ready to recite..."
sleep 2
echo "Recording for 15 seconds - GO!"
termux-microphone-record -f mic_raw.wav -l 15
sleep 16

echo "Converting audio..."
ffmpeg -y -loglevel error -i mic_raw.wav -ar 16000 -ac 1 mic16.wav

echo "Transcribing..."
./build/bin/whisper-cli -m models/ggml-base-ar-quran-f16-fixed.bin -f mic16.wav -l ar -nt -otxt -of mic_result

echo "Matching..."
python quran_match.py mic_result.txt > result.txt

termux-notification --title "Quran Match Result" --content "$(cat result.txt)"
echo "Done - check your notification shade."
