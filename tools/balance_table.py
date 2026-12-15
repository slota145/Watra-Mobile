#!/usr/bin/env python3
"""Tabela z pomiarów balansu (tools/balance_sim.gd): czyta wiersze `ROW;…` z plików z wynikami bota i wypisuje
zestawienie - dla każdego poziomu lochu i profilu: ile prób, poziom postaci, czas wyprawy, najniższy stan zdrowia.
Kilka przebiegów tego samego profilu (różne `ziarno`) uśrednia.

Użycie: python tools/balance_table.py wyniki/*.log
"""
import sys
from collections import defaultdict

rows = defaultdict(list)  # (profil, broń) -> poziom -> lista wyników
for path in sys.argv[1:]:
    for line in open(path, encoding="utf-8", errors="replace"):
        if not line.startswith("ROW;"):
            continue
        p = line.strip().split(";")
        key = (p[1], p[2])
        rows[key].append({
            "level": int(p[3]), "attempts": int(p[4]), "hero": int(p[5]), "won": p[6] == "1",
            "bar": float(p[7]), "boss": float(p[8]), "time": float(p[9]), "hurt": float(p[10]), "low": float(p[11]),
            "why": p[12] if len(p) > 12 else "", "run": path,
        })

for key in sorted(rows):
    data = rows[key]
    runs = sorted({r["run"] for r in data})
    print(f"\n## Profil: {key[0]}, broń: {key[1]} (przebiegów: {len(runs)})\n")
    print("| Loch | Przeszło | Prób | Postać | Pasek żaru | Boss | Najmniej zdrowia |")
    print("|---:|:---:|---:|---:|---:|---:|---:|")
    for level in sorted({r["level"] for r in data}):
        at = [r for r in data if r["level"] == level]
        won = [r for r in at if r["won"]]
        avg = lambda k, src=won or at: sum(r[k] for r in src) / len(src)
        bar = f"{avg('bar'):.0f} s" if won else "-"
        boss = f"{avg('boss'):.0f} s" if won else "-"
        low = f"{avg('low') * 100:.0f}%" if won else ", ".join(sorted({r['why'] for r in at}))
        print(f"| {level} | {len(won)}/{len(runs)} | {sum(r['attempts'] for r in at) / len(at):.1f} | "
              f"{avg('hero', at):.0f} | {bar} | {boss} | {low} |")
