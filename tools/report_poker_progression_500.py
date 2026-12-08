"""Summarize complete current-build progression runs, validating exactly 500 seeds."""
import collections
import json
import statistics
from pathlib import Path

root = Path(__file__).resolve().parents[1]
rows = []
for path in root.glob("reports/poker-progression-current-500-*.jsonl"):
    rows.extend(json.loads(line) for line in path.read_text(encoding="utf-8").splitlines())
assert len(rows) == 500 and sorted(r["index"] for r in rows) == list(range(500))
assert len({r["seed"] for r in rows}) == 500
assert not any(r["loss_to"] == "stage_cap" for r in rows), "Capped runs need extending"
rows.sort(key=lambda r: r["index"])
stage_rows = []
for stage in range(1, max(r["stage_reached"] for r in rows) + 1):
    attempts = [a for r in rows for a in r["boss_attempts"] if a["stage"] == stage]
    reached = sum(r["stage_reached"] >= stage for r in rows)
    wins = sum(a["won"] for a in attempts)
    failures = [a for a in attempts if not a["won"]]
    stage_rows.append({
        "stage": stage, "runs_reached": reached, "boss_attempts": len(attempts),
        "boss_wins": wins, "boss_losses": len(failures),
        "boss_win_percent": round(100 * wins / len(attempts), 2) if attempts else None,
        "cpu_losses": sum(r["stage_reached"] == stage and r["loss_to"] == "cpu" for r in rows),
        "median_failed_boss_target_fraction": round(statistics.median(a["score"] / a["target"] for a in failures), 3) if failures else None,
    })
best = max(rows, key=lambda r: (r["stage_reached"], r["bosses_defeated"], r["score"]))
best_score = max(rows, key=lambda r: r["score"])
appearances = collections.Counter(j["name"] for r in rows for j in r["build"])
deep = [r for r in rows if r["stage_reached"] >= 5]
deep_appearances = collections.Counter(j["name"] for r in deep for j in r["build"])
summary = {
    "date": "2026-12-07", "runs": len(rows),
    "build": "OgreAndOdds-CrispRanks.exe", "joker_count": 38,
    "method": "Current engine AI plays both sides with independent shops. Full fresh runs: normal $8, zero starting Jokers, real purchases, discards, four plays and solo bosses. No injected money or fixed builds. Cosmetic timing/audio and save writes skipped only. Stage safety cap 25; no completed run reached it.",
    "median_stage_reached": statistics.median(r["stage_reached"] for r in rows),
    "mean_stage_reached": round(statistics.mean(r["stage_reached"] for r in rows), 3),
    "furthest_stage_reached": best["stage_reached"],
    "most_bosses_defeated": max(r["bosses_defeated"] for r in rows),
    "run_end_causes": dict(collections.Counter(r["loss_to"] for r in rows)),
    "total_rounds": sum(r["rounds"] for r in rows),
    "total_decisions": sum(r["decisions"] for r in rows),
    "stages": stage_rows, "best_progression_run": best, "highest_score_run": best_score,
    "highest_single_hand": max(r["highest_hand"] for r in rows),
    "final_joker_appearances": dict(appearances.most_common()),
    "stage_5_plus_runs": len(deep), "stage_5_plus_final_jokers": dict(deep_appearances.most_common()),
    "limitations": "A benchmark of the current AI's greedy hand/discard choices and shop valuation; not optimal human play, an exhaustive balance proof, or isolated causal Joker comparisons. Both player and CPU builds persist across stages.",
}
destination = root / "reports/poker-progression-500-summary.json"
destination.write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
print(json.dumps({key: value for key, value in summary.items() if key not in ["best_progression_run", "highest_score_run", "final_joker_appearances", "stage_5_plus_final_jokers"]}, indent=2))
print("BEST RUN", json.dumps({key:best[key] for key in ["index","seed","stage_reached","loss_to","score","highest_hand","build","levels","boss_attempts"]}, ensure_ascii=False))
print("SUMMARY", destination)
