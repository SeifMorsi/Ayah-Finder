#!/data/data/com.termux/files/usr/bin/bash
# Ayah Finder installer for Termux. Safe to re-run: finished steps are skipped.
set -e

# ---- EDIT THESE THREE BEFORE PUBLISHING ----
REPO_RAW="https://raw.githubusercontent.com/YOUR_GITHUB_USER/ayah-finder/main"
MODEL_URL="https://huggingface.co/YOUR_USER/YOUR_REPO/resolve/main/ggml-base-ar-quran-f16-fixed.bin"
WHISPER_REF="master"   # better: pin to the exact commit hash that works for you
# --------------------------------------------

DIR="$HOME/whisper.cpp"
MODEL="ggml-base-ar-quran-f16-fixed.bin"

echo "== 1/6 Installing packages =="
pkg update -y
pkg install -y git cmake clang make ffmpeg python termux-api curl

echo "== 2/6 Installing Python packages =="
if python -c "import rapidfuzz" 2>/dev/null; then
  echo "rapidfuzz already installed."
else
  pip install scikit-build-core pybind11 setuptools
  pip install --no-build-isolation rapidfuzz
fi

echo "== 3/6 Getting whisper.cpp =="
if [ ! -d "$DIR/.git" ]; then
  git clone https://github.com/ggml-org/whisper.cpp "$DIR"
  git -C "$DIR" checkout "$WHISPER_REF"
fi

echo "== 4/6 Building whisper.cpp (this can take 10-20 minutes, keep the screen on) =="
if [ ! -x "$DIR/build/bin/whisper-cli" ]; then
  cd "$DIR"
  cmake -B build -DGGML_NO_OPENMP=ON
  cmake --build build -j2 --config Release
else
  echo "Already built."
fi

echo "== 5/6 Downloading model and files =="
mkdir -p "$DIR/models"
curl -L --fail -C - -o "$DIR/models/$MODEL" "$MODEL_URL"
for f in identify.sh quran_match.py surah_names.py quran_data.json; do
  curl -L --fail -o "$DIR/$f" "$REPO_RAW/$f"
done
chmod +x "$DIR/identify.sh"

echo "== 6/6 Creating home-screen shortcut =="
mkdir -p "$HOME/.shortcuts"
cat > "$HOME/.shortcuts/quran_identify.sh" << 'SH'
#!/data/data/com.termux/files/usr/bin/bash
exec "$HOME/whisper.cpp/identify.sh"
SH
chmod +x "$HOME/.shortcuts/quran_identify.sh"

echo
echo "Installed. Last steps:"
echo " - Install the Termux:API and Termux:Widget apps (same source as Termux)."
echo " - Allow microphone access when asked, and 'display over other apps' for Termux."
echo " - Long-press your home screen > Widgets > Termux:Widget, then tap quran_identify."
echo " - Or test now with:  ~/whisper.cpp/identify.sh"
