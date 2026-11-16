#!/bin/bash
#PBS -V
#PBS -N test_fastp_ta16
#PBS -l nodes=1:ppn=10,walltime=24:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch3/userdata3/ahead/thesis_genome/test_ta16_fastp.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

R1="/usr/scratch3/userdata3/ahead/thesis_genome/25530Bck_N26035/25530Bck_psic-ta16_S160_L005_R1_001.fastq.gz"
R2="/usr/scratch3/userdata3/ahead/thesis_genome/25530Bck_N26035/25530Bck_psic-ta16_S160_L005_R2_001.fastq.gz"

OUTDIR="/usr/scratch3/userdata3/ahead/thesis_genome/test_trim"
mkdir -p "$OUTDIR"

echo "Starting ta16 test at $(date)"
echo "R1: $R1"
echo "R2: $R2"
echo "Using fastp at: $(which fastp)"
echo "Environment: ${CONDA_DEFAULT_ENV:-unknown}"

fastp \
    -i "$R1" \
    -I "$R2" \
    -o "$OUTDIR/25530Bck_psic-ta16_S160_L005_R1_001.trimmed.fastq.gz" \
    -O "$OUTDIR/25530Bck_psic-ta16_S160_L005_R2_001.trimmed.fastq.gz" \
    --trim_poly_g \
    --cut_right \
    --cut_mean_quality 20 \
    --detect_adapter_for_pe \
    --length_required 50 \
    --thread 4 \
    --html "$OUTDIR/25530Bck_psic-ta16_S160_L005_fastp.html" \
    --json "$OUTDIR/25530Bck_psic-ta16_S160_L005_fastp.json"

echo "Finished ta11 test at $(date)"i
