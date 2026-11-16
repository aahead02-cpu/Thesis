#!/bin/bash
#PBS -V
#PBS -N fastp_siculus
#PBS -l nodes=1:ppn=20
#PBS -q batch
#PBS -j oe
#PBS -l walltime=500:00:00
#PBS -o /usr/scratch3/userdata3/ahead/thesis_genome/fastp_siculus.log

set -euo pipefail

source ~/miniconda3/etc/profile.d/conda.sh
conda activate genomics

OUT="/usr/scratch3/userdata3/ahead/thesis_genome/thesis_genome_trimmed"
mkdir -p "$OUT"

exec > "/usr/scratch3/userdata3/ahead/thesis_genome/fastp_siculus_${PBS_JOBID:-manual}.log" 2>&1

LIST="${LIST:?ERROR: submit with qsub -v LIST=/path/to/R1_half_aa fastp_siculus_split.sh}"

THREADS_PER_SAMPLE=4
MAX_JOBS=5

echo "========== Started at $(date) =========="
echo "Job ID: ${PBS_JOBID:-manual}"
echo "Host: $(hostname)"
echo "Input list: $LIST"
echo "Output directory: $OUT"
echo "Threads per sample: $THREADS_PER_SAMPLE"
echo "Max simultaneous samples: $MAX_JOBS"

is_valid_gzip() {
    local f="$1"
    [[ -s "$f" ]] && gzip -t "$f" 2>/dev/null
}

run_fastp() {
    local R1="$1"
    local R2="${R1/_R1_/_R2_}"

    if [[ ! -f "$R2" ]]; then
        echo "WARNING: Missing R2 for $R1"
        return 0
    fi

    local BASE_R1 BASE_R2
    BASE_R1="$(basename "$R1" .fastq.gz)"
    BASE_R2="$(basename "$R2" .fastq.gz)"

    local OUT_R1 OUT_R2 OUT_HTML OUT_JSON
    OUT_R1="$OUT/${BASE_R1}.trimmed.fastq.gz"
    OUT_R2="$OUT/${BASE_R2}.trimmed.fastq.gz"
    OUT_HTML="$OUT/${BASE_R1}_fastp_trimmed.html"
    OUT_JSON="$OUT/${BASE_R1}_fastp_trimmed.json"

    if is_valid_gzip "$OUT_R1" && \
       is_valid_gzip "$OUT_R2" && \
       [[ -s "$OUT_HTML" && -s "$OUT_JSON" ]]; then
        echo "========== Skipping $BASE_R1 already complete and valid at $(date) =========="
        return 0
    fi

    echo "========== Starting $BASE_R1 at $(date) =========="

    rm -f "$OUT_R1" "$OUT_R2" "$OUT_HTML" "$OUT_JSON"

    if fastp \
        -i "$R1" \
        -I "$R2" \
        -o "$OUT_R1" \
        -O "$OUT_R2" \
        --trim_poly_g \
        --cut_right \
        --cut_mean_quality 20 \
        --detect_adapter_for_pe \
        --length_required 50 \
        --thread "$THREADS_PER_SAMPLE" \
        --html "$OUT_HTML" \
        --json "$OUT_JSON"; then

        if is_valid_gzip "$OUT_R1" && is_valid_gzip "$OUT_R2"; then
            echo "========== Finished $BASE_R1 successfully at $(date) =========="
        else
            echo "ERROR: fastp finished but gzip validation failed for $BASE_R1" >&2
            return 1
        fi
    else
        echo "ERROR: fastp failed for $BASE_R1 at $(date)" >&2
        return 1
    fi
}

export OUT THREADS_PER_SAMPLE
export -f is_valid_gzip
export -f run_fastp

echo "========== Checking list =========="
echo "Samples in list: $(wc -l < "$LIST")"

echo "========== Launching fastp =========="

cat "$LIST" | xargs -n 1 -P "$MAX_JOBS" bash -c 'run_fastp "$1"' _

echo "========== Finished all samples in $LIST at $(date) =========="
