#!/data/data/com.termux/files/usr/bin/bash
# Ayah Finder installer for Termux. Safe to re-run: finished steps are skipped.
set -e

REPO_RAW="https://raw.githubusercontent.com/SeifMorsi/Ayah-Finder/main"
MODEL_URL="https://github.com/SeifMorsi/Ayah-Finder/releases/download/v1/ggml-base-ar-quran-f16-fixed.bin"
WHISPER_REF="eacbd8234c6654cdbf2c377f72b2106875479bdc"
# --------------------------------------------

DIR="$HOME/whisper.cpp"
MODEL="ggml-base-ar-quran-f16-fixed.bin"

export DEBIAN_FRONTEND=noninteractive
APT_OPTS='-o Dpkg::Options::=--force-confold'

echo "== 1/6 Installing packages =="
if ! pkg update -y; then
  echo "Mirror problem - switching to the main Termux server..."
  rm -f "$PREFIX/etc/apt/sources.list"
  echo "deb https://packages-cf.termux.dev/apt/termux-main stable main" > "$PREFIX/etc/apt/sources.list"
  apt-get update
fi
# Full upgrade first: a partial upgrade can break ffmpeg and other tools.
apt-get -y $APT_OPTS upgrade
apt-get -y $APT_OPTS install git cmake clang make ffmpeg python termux-api curl

echo "== 2/6 Installing Python packages =="
if python -c "import rapidfuzz" 2>/dev/null; then
  echo "rapidfuzz already installed."
else
  pip install scikit-build-core pybind11 setuptools hatch-fancy-pypi-readme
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
if [ ! -s "$DIR/models/$MODEL" ]; then
  curl -L --fail -C - -o "$DIR/models/$MODEL.part" "$MODEL_URL"
  mv "$DIR/models/$MODEL.part" "$DIR/models/$MODEL"
else
  echo "Model already downloaded."
fi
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
