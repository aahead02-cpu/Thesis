#!/bin/bash
#PBS -V
#PBS -N 05_make_genomicsdb_shards
#PBS -l nodes=1:ppn=1,walltime=06:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/05_make_genomicsdb_shards.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

REF="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"
OUT="/usr/scratch/userdata/ahead/thesis_genome/split_intervals_genomicsdb"
SHARDS_DIR="${OUT}/shards"

# More shards = smaller jobs, but more files.
# Fewer shards = larger jobs, but fewer files.
SPLITS=48

mkdir -p "$SHARDS_DIR" "$OUT/tmp"

# Remove old shard files so you do not accidentally mix old and new interval lists.
rm -f "${SHARDS_DIR}"/*.interval_list 2>/dev/null || true

# Make sure the reference has required helper files.
[ -f "${REF}.fai" ] || samtools faidx "$REF"

DICT="${REF%.*}.dict"
[ -f "$DICT" ] || gatk CreateSequenceDictionary \
    -R "$REF" \
    -O "$DICT"

# Split the reference into genomic shards.
# These shards will be used for GenomicsDBImport and GenotypeGVCFs.
gatk SplitIntervals \
    -R "$REF" \
    --scatter-count "$SPLITS" \
    -O "$SHARDS_DIR"

# Make a manifest listing all interval files.
# The array job will use this file to decide which interval each task gets.
find "$SHARDS_DIR" -type f -name '*.interval_list' | sort -V \
    > "${SHARDS_DIR}/intervals.list"

echo "Number of interval shards:"
wc -l "${SHARDS_DIR}/intervals.list"

echo "Shards written to:"
echo "$SHARDS_DIR"

echo "First few interval files:"
head "${SHARDS_DIR}/intervals.list"

