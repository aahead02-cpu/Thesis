#!/bin/bash
#PBS -V
#PBS -l nodes=1:ppn=10,walltime=500:00:00
#PBS -N 02_markduplicates
#PBS -j oe
#PBS -q batch
#PBS -o /usr/scratch/userdata/ahead/thesis_genomes/markduplication.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

BAM_DIR="/usr/scratch/userdata/ahead/thesis_genome/bam_files"
FLAGSTAT_DIR="/usr/scratch/userdata/ahead/thesis_genome/flagstats"

mkdir -p "$FLAGSTAT_DIR"

# This loops through every coordinate-sorted BAM.
# Input example:
#   sample1.sorted.bam
#
# Output:
#   sample1.dedup.bam
#   sample1.dedup.bai
#   sample1.dup_metrics.txt
#   sample1_dedup.flagstat.txt

for BAM in "${BAM_DIR}"/*.sorted.bam; do

    SAMPLE=$(basename "$BAM" .sorted.bam)

    echo "Starting duplicate marking for ${SAMPLE} at $(date)"

    gatk --java-options "-Xms4g -Xmx24g" MarkDuplicates \
        -I "$BAM" \
        -O "${BAM_DIR}/${SAMPLE}.dedup.bam" \
        -M "${FLAGSTAT_DIR}/${SAMPLE}.dup_metrics.txt" \
        --CREATE_INDEX true \
        --VALIDATION_STRINGENCY SILENT

    # This gives basic alignment statistics after duplicate marking.
    # These are often reported in papers:
    # total reads, mapped reads, properly paired reads, duplicates, etc.
    samtools flagstat "${BAM_DIR}/${SAMPLE}.dedup.bam" \
        > "${FLAGSTAT_DIR}/${SAMPLE}_dedup.flagstat.txt"

    echo "Finished duplicate marking for ${SAMPLE} at $(date)"

done
       

