#!/usr/bin/env bash

set -uo pipefail

# 用法：
#   ./run_all.sh [runs] [max_passes] [seed] [benchmark_dir]
#
# 例子：
#   ./run_all.sh
#   ./run_all.sh 8 8 2026
#   ./run_all.sh 32 12 2026 benchmark

RUNS="${1:-8}"
PASSES="${2:-8}"
SEED="${3:-2026}"
BENCH_DIR="${4:-benchmark}"

mkdir -p results
mkdir -p results/logs

ALL_SUMMARY="results/all_summary.csv"
ALL_LOG="results/run_all.log"
FAILED="results/failed.txt"

rm -f "$ALL_SUMMARY"
rm -f "$ALL_LOG"
rm -f "$FAILED"

echo "============================================================" | tee -a "$ALL_LOG"
echo " Run all IBM benchmarks" | tee -a "$ALL_LOG"
echo "============================================================" | tee -a "$ALL_LOG"
echo "Runs          : $RUNS" | tee -a "$ALL_LOG"
echo "Max passes    : $PASSES" | tee -a "$ALL_LOG"
echo "Seed          : $SEED" | tee -a "$ALL_LOG"
echo "Benchmark dir : $BENCH_DIR" | tee -a "$ALL_LOG"
echo "============================================================" | tee -a "$ALL_LOG"

echo "[BUILD] Compiling..." | tee -a "$ALL_LOG"

if [[ -f Makefile ]]; then
    if ! make clean >> "$ALL_LOG" 2>&1; then
        echo "[WARN] make clean failed, continue..." | tee -a "$ALL_LOG"
    fi

    if ! make all >> "$ALL_LOG" 2>&1; then
        echo "[ERROR] make all failed. Check $ALL_LOG" | tee -a "$ALL_LOG"
        exit 1
    fi
else
    if ! g++ -O2 -std=c++11 -o main main.cpp solution.cpp Graph.cpp Net.cpp Node.cpp >> "$ALL_LOG" 2>&1; then
        echo "[ERROR] g++ compile failed. Check $ALL_LOG" | tee -a "$ALL_LOG"
        exit 1
    fi
fi

echo "[BUILD] Done." | tee -a "$ALL_LOG"
echo "" | tee -a "$ALL_LOG"

first_summary=1
total_start=$SECONDS

for i in $(seq 1 18)
do
    id=$(printf "%02d" "$i")

    bench_file="${BENCH_DIR}/ibm${id}.hgr"

    # 如果文件名是大写 IBM01.hgr，也兼容
    if [[ ! -f "$bench_file" ]]; then
        bench_file="${BENCH_DIR}/IBM${id}.hgr"
    fi

    if [[ ! -f "$bench_file" ]]; then
        echo "[SKIP] ibm${id}: benchmark file not found" | tee -a "$ALL_LOG"
        echo "ibm${id}: file not found" >> "$FAILED"
        continue
    fi

    base="$(basename "$bench_file")"
    base="${base%.*}"

    log_file="results/logs/${base}.log"

    echo "============================================================" | tee -a "$ALL_LOG"
    echo "[RUN] $bench_file" | tee -a "$ALL_LOG"
    echo "[CMD] ./main \"$bench_file\" \"$RUNS\" \"$PASSES\" \"$SEED\"" | tee -a "$ALL_LOG"
    echo "============================================================" | tee -a "$ALL_LOG"

    start=$SECONDS

    if ./main "$bench_file" "$RUNS" "$PASSES" "$SEED" 2>&1 | tee "$log_file"; then
        elapsed=$((SECONDS - start))

        echo "[OK] ${base} finished in ${elapsed}s" | tee -a "$ALL_LOG"

        # 如果你的程序已经输出到 results/，这里不会重复移动
        # 如果你的程序仍然输出到当前目录，这里会自动移动进 results/
        for f in "${base}_partition.txt" "${base}_runs.csv" "${base}_summary.csv"
        do
            if [[ -f "$f" ]]; then
                mv "$f" "results/$f"
            fi
        done

        summary_file="results/${base}_summary.csv"

        if [[ -f "$summary_file" ]]; then
            if [[ "$first_summary" -eq 1 ]]; then
                cat "$summary_file" > "$ALL_SUMMARY"
                first_summary=0
            else
                tail -n +2 "$summary_file" >> "$ALL_SUMMARY"
            fi
        else
            echo "[WARN] summary file not found for ${base}" | tee -a "$ALL_LOG"
            echo "${base}: summary file not found" >> "$FAILED"
        fi

    else
        elapsed=$((SECONDS - start))

        echo "[FAIL] ${base} failed after ${elapsed}s" | tee -a "$ALL_LOG"
        echo "${base}: run failed" >> "$FAILED"
    fi

    echo "" | tee -a "$ALL_LOG"
done

total_elapsed=$((SECONDS - total_start))

echo "============================================================" | tee -a "$ALL_LOG"
echo "[DONE] All benchmarks finished." | tee -a "$ALL_LOG"
echo "[TIME] Total elapsed: ${total_elapsed}s" | tee -a "$ALL_LOG"
echo "[SAVE] Combined summary: $ALL_SUMMARY" | tee -a "$ALL_LOG"
echo "[SAVE] Full log        : $ALL_LOG" | tee -a "$ALL_LOG"
echo "[SAVE] Per-case logs   : results/logs/" | tee -a "$ALL_LOG"

if [[ -f "$FAILED" ]]; then
    echo "[WARN] Some cases failed or were skipped. See $FAILED" | tee -a "$ALL_LOG"
else
    echo "[OK] No failed cases." | tee -a "$ALL_LOG"
fi

echo "============================================================" | tee -a "$ALL_LOG"
