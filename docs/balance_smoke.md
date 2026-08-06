# 数值冒烟

历史纸面结果（旧 12/6 周基线，仅作对照，**勿当现行目标**）：

```
wage/turn=15 cash0=60
full12 naive: seeds=40 avg_end=73.0 bankrupt=7/40 (18%)
full12 smart: seeds=40 avg_end=52.3 bankrupt=13/40 (32%)
demo6 smart: seeds=40 avg_end=58.8 bankrupt=0/40 (0%)
```

## 现行冻结（2026-08 Demo 锁）

见 [`balance_demo.md`](balance_demo.md)：Demo **9** / 完整 **18** / 续命 **4** / 周 **32s** / `WORK_PACE` **0.55**。

改数值后请重跑：

```bash
.venv/bin/python tools/balance_smoke.py
```
