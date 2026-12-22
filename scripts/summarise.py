#!/usr/bin/env python3
"""Summarise docs/results.csv into docs/evidence/summary.csv and charts."""
import pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
SRC, OUT = "docs/results.csv", "docs/evidence"
df = pd.read_csv(SRC)
df["seconds"] = pd.to_numeric(df["seconds"], errors="coerce")
OK = {"success", "recovered", "firing", "blocked"}
def ok(r):   # for E2 the correct behaviour IS a rollback
    return r["outcome"] == "rolled-back" if r["experiment"] == "E2" else r["outcome"] in OK
df["ok"] = df.apply(ok, axis=1)
g = df.groupby(["experiment", "path", "action"])
s = g.agg(runs=("ok", "size"), successes=("ok", "sum"),
          mean_s=("seconds", "mean"), median_s=("seconds", "median"),
          min_s=("seconds", "min"), max_s=("seconds", "max")).round(2).reset_index()
s["success_rate_%"] = (100 * s["successes"] / s["runs"]).round(0)
s.to_csv(f"{OUT}/summary.csv", index=False)
print(s.to_string(index=False))
lab = s["experiment"] + " " + s["path"]
fig, ax = plt.subplots(figsize=(8, 4)); ax.bar(lab, s["median_s"])
ax.set_ylabel("median seconds"); ax.set_title("Median time per experiment"); plt.xticks(rotation=45, ha="right")
plt.tight_layout(); fig.savefig(f"{OUT}/median_seconds.png", dpi=150)
fig, ax = plt.subplots(figsize=(8, 4)); ax.bar(lab, s["success_rate_%"]); ax.set_ylim(0, 105)
ax.set_ylabel("success %"); ax.set_title("Success rate per experiment"); plt.xticks(rotation=45, ha="right")
plt.tight_layout(); fig.savefig(f"{OUT}/success_rate.png", dpi=150)
