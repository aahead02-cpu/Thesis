#!/bin/bash
#PBS -V
#PBS -N Coverage_check
#PBS -l nodes=1:ppn=10,walltime=10:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/Coverage_check.log
set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

cd /usr/scratch/userdata/ahead/thesis_genome/bam_files

for bam in *.dedup.bam
do
sample=$(basename "$bam" .dedup.bam)

samtools coverage "$bam" | \
awk -v s="$sample" '
BEGIN{sumcov=0; sumbases=0}
NR>1 {
sumcov += $7 * $3
sumbases += $3
}
END {
print s "\t" sumcov/sumbases
}'
done > mean_coverage_per_sample.txt 

