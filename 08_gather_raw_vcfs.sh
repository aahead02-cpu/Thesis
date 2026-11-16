#!/bin/bash
#PBS -V
#PBS -N 08_gather_raw_vcfs
#PBS -l nodes=1:ppn=1,walltime=24:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/08_gather_raw_vcfs.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

RAW_VCF_DIR="/usr/scratch/userdata/ahead/thesis_genome/raw_joint_vcfs"

FINAL_DIR="/usr/scratch/userdata/ahead/thesis_genome/final_vcfs"

mkdir -p "$FINAL_DIR"

RAW_COHORT_VCF="${FINAL_DIR}/siculus_samples.raw.vcf.gz"

# Build input list for GatherVcfs.
# Each shard VCF becomes one -I argument.
VCF_INPUTS=()

for VCF in $(ls "${RAW_VCF_DIR}"/cohort_raw_shard_*.vcf.gz | sort -V); do
    VCF_INPUTS+=("-I" "$VCF")
done

echo "Gathering raw shard VCFs"
echo "Number of shard VCFs:"
ls "${RAW_VCF_DIR}"/cohort_raw_shard_*.vcf.gz | wc -l

# GatherVcfs concatenates non-overlapping VCF shards into one VCF.
gatk GatherVcfs \
    "${VCF_INPUTS[@]}" \
    -O "$RAW_COHORT_VCF"

gatk IndexFeatureFile \
    -I "$RAW_COHORT_VCF"

echo "Final raw cohort VCF:"
echo "$RAW_COHORT_VCF"

echo "Finished gathering at $(date)"

