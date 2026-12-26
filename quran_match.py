import json
import re
import sys
from rapidfuzz import fuzz
from surah_names import SURAH_NAMES

QURAN_DATA_PATH = "quran_data.json"
CONFIDENCE_THRESHOLD = 60
MIN_WORDS_FOR_PARTIAL = 3
LENGTH_RATIO_FOR_PARTIAL = 0.75  # query must be shorter than this fraction of target's length

ARABIC_DIACRITICS = re.compile(r"[\u0610-\u061A\u064B-\u065F\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0670]")
BISMILLAH_PREFIX = re.compile(r"^بسم الله الرحمن الرحيم\s*")

def normalize_arabic(text):
    text = ARABIC_DIACRITICS.sub("", text)
    text = re.sub(r"[إأآا]", "ا", text)
    text = text.replace("ة", "ه")
    text = text.replace("ى", "ي")
    text = re.sub(r"\s+", " ", text).strip()
    return text

def strip_bismillah(r):
    if r["ayah_number"] == 1 and r["surah_number"] != 1:
        return BISMILLAH_PREFIX.sub("", r["text"])
    return r["text"]

def load_corpus():
    with open(QURAN_DATA_PATH, "r", encoding="utf-8") as f:
        records = json.load(f)
    for r in records:
        r["_display"] = strip_bismillah(r)
        r["_normalized"] = normalize_arabic(r["_display"])
    return records

def compute_score(query_norm, query_word_count, target_norm):
    full_score = (fuzz.ratio(query_norm, target_norm) + fuzz.token_sort_ratio(query_norm, target_norm)) / 2

    is_short_snippet = (
        query_word_count >= MIN_WORDS_FOR_PARTIAL
        and len(query_norm) < len(target_norm) * LENGTH_RATIO_FOR_PARTIAL
    )
    if is_short_snippet:
        partial_score = (fuzz.partial_ratio(query_norm, target_norm) + fuzz.partial_token_sort_ratio(query_norm, target_norm)) / 2
        return max(full_score, partial_score)

    return full_score

def match(query_text, corpus, top_n=3):
    query_norm = normalize_arabic(query_text)
    query_word_count = len(query_norm.split())
    scored = []
    for r in corpus:
        score = compute_score(query_norm, query_word_count, r["_normalized"])
        scored.append((score, r))
    scored.sort(key=lambda x: x[0], reverse=True)
    return scored[:top_n]

def label(r):
    name = SURAH_NAMES.get(r["surah_number"], "?")
    return f"سورة {name} ({r['surah_number']}:{r['ayah_number']})"

if __name__ == "__main__":
    with open(sys.argv[1], "r", encoding="utf-8") as f:
        transcribed = f.read().strip()

    corpus = load_corpus()
    results = match(transcribed, corpus)

    print("Transcribed:", transcribed)
    print()
    top_score, top = results[0]
    if top_score >= CONFIDENCE_THRESHOLD:
        print(f"Best match: {label(top)} — {top_score:.1f}%")
    else:
        print(f"No confident match (best was {top_score:.1f}%)")

    print()
    print("Top candidates:")
    for score, r in results:
        print(f"  {label(r)} — {score:.1f}%  {r['_display'][:40]}")
