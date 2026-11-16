#!/bin/bash
#PBS -V
#PBS -N 09_hard_filter_variants
#PBS -l nodes=1:ppn=1,walltime=24:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/09_hard_filter_variants.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

REF="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"

FINAL_DIR="/usr/scratch/userdata/ahead/thesis_genome/final_vcfs"

mkdir -p "${FINAL_DIR}/raw" "${FINAL_DIR}/flagged"

RAW_VCF="${FINAL_DIR}/siculus_samples.raw.sorted.vcf.gz"

SNP_RAW="${FINAL_DIR}/siculus_samples.raw.snps.vcf.gz"
INDEL_RAW="${FINAL_DIR}/siculus_samples.raw.indels.vcf.gz"

SNP_FILTERED="${FINAL_DIR}/siculus_samples.filtered.snps.vcf.gz"
INDEL_FILTERED="${FINAL_DIR}/siculus_samples.filtered.indels.vcf.gz"

FINAL_FILTERED="${FINAL_DIR}/siculus_samples.filtered.combined.vcf.gz"

echo "Starting hard filtering at $(date)"

# Separate SNPs and indels because they usually need different filters.
gatk SelectVariants \
    -R "$REF" \
    -V "$RAW_VCF" \
    --select-type-to-include SNP \
    -O "$SNP_RAW"

gatk SelectVariants \
    -R "$REF" \
    -V "$RAW_VCF" \
    --select-type-to-include INDEL \
    -O "$INDEL_RAW"

# Hard-filter SNPs.
#
# These are common starting filters, not universal truth.
# You should inspect your data before final publication.
#
# QD < 2.0:
#   variant quality is low relative to depth
#
# FS > 60.0:
#   evidence of strand bias
#
# SOR > 3.0:
#   another strand-bias metric
#
# MQ < 40.0:
#   low mapping quality
#
# MQRankSum < -12.5:
#   reads supporting alternate allele map worse than reference reads
#
# ReadPosRankSum < -8.0:
#   alternate alleles tend to occur near read ends
gatk VariantFiltration \
    -R "$REF" \
    -V "$SNP_RAW" \
    -O "$SNP_FILTERED" \
    --filter-name "QD_lt_2" \
    --filter-expression "QD < 2.0" \
    --filter-name "FS_gt_60" \
    --filter-expression "FS > 60.0" \
    --filter-name "SOR_gt_3" \
    --filter-expression "SOR > 3.0" \
    --filter-name "MQ_lt_40" \
    --filter-expression "MQ < 40.0" \
    --filter-name "MQRankSum_lt_neg12_5" \
    --filter-expression "MQRankSum < -12.5" \
    --filter-name "ReadPosRankSum_lt_neg8" \
    --filter-expression "ReadPosRankSum < -8.0"

# Hard-filter indels.
#
# Indels are noisier than SNPs, so the thresholds differ.
gatk VariantFiltration \
    -R "$REF" \
    -V "$INDEL_RAW" \
    -O "$INDEL_FILTERED" \
    --filter-name "QD_lt_2" \
    --filter-expression "QD < 2.0" \
    --filter-name "FS_gt_200" \
    --filter-expression "FS > 200.0" \
    --filter-name "SOR_gt_10" \
    --filter-expression "SOR > 10.0" \
    --filter-name "ReadPosRankSum_lt_neg20" \
    --filter-expression "ReadPosRankSum < -20.0"

# Combine filtered SNPs and filtered indels back together.
gatk MergeVcfs \
    -I "$SNP_FILTERED" \
    -I "$INDEL_FILTERED" \
    -O "$FINAL_FILTERED"

gatk IndexFeatureFile \
    -I "$FINAL_FILTERED"

echo "Filtered combined VCF:"
echo "$FINAL_FILTERED"

echo "Finished hard filtering at $(date)"

