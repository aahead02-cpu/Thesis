#!/bin/bash
#PBS -V
#PBS -l nodes=1:ppn=10,walltime=500:00:00
#PBS -N 02.2_flagstat_report
#PBS -j oe
#PBS -q batch
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/flagstat report.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

FLAGSTAT_DIR="/usr/scratch/userdata/ahead/thesis_genome/flagstats"

cd ${FLAGSTAT_DIR}

echo -e "Sample\tTotal_Reads\tMapped_Reads\tMapped_Pct\tProperly_Paired\tProperly_Paired_Pct" \
> flagstat_summary.tsv

for FILE in ${FLAGSTAT_DIR}/*_dedup.flagstat.txt; do

    SAMPLE=$(basename "$FILE" _dedup.flagstat.txt)

    TOTAL=$(grep "in total" "$FILE" | head -1 | cut -d' ' -f1)

    MAPPED=$(grep " mapped (" "$FILE" | grep -v "primary mapped" | cut -d' ' -f1)

    MAPPED_PCT=$(grep " mapped (" "$FILE" | grep -v "primary mapped" | \
        sed -E 's/.*\(([0-9.]+)%.*/\1/')

    PP=$(grep "properly paired" "$FILE" | cut -d' ' -f1)

    PP_PCT=$(grep "properly paired" "$FILE" | \
        sed -E 's/.*\(([0-9.]+)%.*/\1/')

    echo -e "${SAMPLE}\t${TOTAL}\t${MAPPED}\t${MAPPED_PCT}\t${PP}\t${PP_PCT}" \
    >> flagstat_summary.tsv

done

echo -e "Sample\tPercent_Duplicates" > duplicate_summary.tsv

for FILE in ${FLAGSTAT_DIR}/*.dup_metrics.txt; do

    SAMPLE=$(basename "$FILE" .dup_metrics.txt)

    DUP=$(grep -A1 "^LIBRARY" "$FILE" | tail -1 | awk '{print $9}')

    echo -e "${SAMPLE}\t${DUP}" >> duplicate_summary.tsv

done
