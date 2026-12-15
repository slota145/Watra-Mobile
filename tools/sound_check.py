"""Szuka uciętych dźwięków w assets/ (**/*.ogg): plik, który w ostatnich 20 ms jest głośniejszy niż 25% swojego
szczytu, urywa się w pół dźwięku (słychać trzask albo ucięcie). Naprawa: łagodne wyciszenie końcówki, np.
ffmpeg -i plik.ogg -af "afade=t=out:st=<długość-0.1>:d=0.1" -c:a libvorbis -q:a 6 nowy.ogg

Uruchom: python tools/sound_check.py   (potrzebny ffmpeg; kod wyjścia 1, gdy coś jest ucięte)"""
import array
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RATE = 22050
LIMIT = 0.25


def main() -> int:
    bad = 0
    for path in sorted(glob.glob(os.path.join(ROOT, "assets", "**", "*.ogg"), recursive=True)):
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-f", "s16le", "-"],
                             capture_output=True, check=True).stdout
        samples = array.array("h", raw)
        peak = max((abs(s) for s in samples), default=0) or 1
        end = max((abs(s) for s in samples[-RATE // 50:]), default=0) / peak
        name = os.path.relpath(path, ROOT)
        if end > LIMIT:
            bad += 1
            print("UCIĘTY %s - koniec %d%% szczytu" % (name, round(end * 100)))
    print("sprawdzono, uciętych: %d" % bad)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
