#!/bin/bash
#PBS -V
#PBS -N 04_make_sample_map
#PBS -l nodes=1:ppn=4,walltime=01:00:00
#PBS -j oe
#PBS -q batch
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/04_make_sample_map.log

set -euo pipefail

GVCF_DIR="/usr/scratch/userdata/ahead/thesis_genome/sic_gvcfs"
OUTPUT_DIR="/usr/scratch/userdata/ahead/thesis_genome/sample_map"
SAMPLE_MAP="${OUTPUT_DIR}/sample_map.txt"

mkdir -p "$OUTPUT_DIR"

if [ -f "$SAMPLE_MAP" ]; then
    echo "Removing existing sample map:"
    echo "$SAMPLE_MAP"
    rm -f "$SAMPLE_MAP"
fi

echo "Creating sample map from GVCFs in:"
echo "$GVCF_DIR"

# The sample map has two columns:
#
# sample_name    full/path/to/sample.g.vcf.gz
#
# Example:
# psic-ta45   /path/psic-ta45.g.vcf.gz
#
# GenomicsDBImport needs this exact structure.

ls -1 "${GVCF_DIR}"/*.g.vcf.gz | sort -V | \
awk -F/ '{
    f=$NF
    sub(/\.g\.vcf\.gz$/, "", f)
    print f "\t" $0
}' > "$SAMPLE_MAP"

echo "Sample map saved to:"
echo "$SAMPLE_MAP"

echo "Number of samples in sample map:"
wc -l "$SAMPLE_MAP"

echo "First few lines:"
head "$SAMPLE_MAP"

# IMPORTANT:
# If you have an outgroup sample, its .g.vcf.gz must be in GVCF_DIR
# before this script runs, otherwise it will not be included.

