#!/bin/bash
#PBS -V
#PBS -N 07_genotypegvcfs
#PBS -l nodes=1:ppn=1,walltime=500:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/07_genotypegvcfs.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

REF="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"

GENOMICSDB_DIR="/usr/scratch/userdata/ahead/thesis_genome/genomicsdb_workspaces"

RAW_VCF_DIR="/usr/scratch/userdata/ahead/thesis_genome/raw_joint_vcfs"

mkdir -p "$RAW_VCF_DIR"

WORKSPACE="${GENOMICSDB_DIR}/shard_${PBS_ARRAYID}"

OUT_VCF="${RAW_VCF_DIR}/cohort_raw_shard_${PBS_ARRAYID}.vcf.gz"

echo "Starting GenotypeGVCFs"
echo "Array task: ${PBS_ARRAYID}"
echo "Workspace: ${WORKSPACE}"
echo "Output VCF: ${OUT_VCF}"
echo "Started at: $(date)"

# GenotypeGVCFs makes actual genotype calls across all samples.
#
# Input:
#   one GenomicsDB workspace
#
# Output:
#   one raw cohort VCF for that genomic shard
#
# This is the point where your GVCF data becomes real cohort-level VCF data.
gatk --java-options "-Xms4g -Xmx28g" GenotypeGVCFs \
    -R "$REF" \
    -V "gendb://${WORKSPACE}" \
    -O "$OUT_VCF"

gatk IndexFeatureFile \
    -I "$OUT_VCF"

echo "Finished GenotypeGVCFs for shard ${PBS_ARRAYID} at $(date)"

