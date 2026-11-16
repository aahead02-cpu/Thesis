#!/bin/bash
#PBS -V
#PBS -l nodes=1:ppn=4,walltime=500:00:00
#PBS -N 03_haplotypecaller_gvcf
#PBS -j oe
#PBS -q batch
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/haplotypecaller_gvcf.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

BAM_DIR="/usr/scratch/userdata/ahead/thesis_genome/bam_files"
GVCF_DIR="/usr/scratch/userdata/ahead/thesis_genome/sic_gvcfs"
REF="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"

mkdir -p "$GVCF_DIR"

# GATK requires a FASTA index and sequence dictionary.
# These only need to be created once.
[ -f "${REF}.fai" ] || samtools faidx "$REF"

DICT="${REF%.*}.dict"
[ -f "$DICT" ] || gatk CreateSequenceDictionary \
    -R "$REF" \
    -O "$DICT"

# Build a stable list of deduplicated BAM files.
# Sorting matters because PBS_ARRAYID depends on this order.
mapfile -t BAMS < <(ls "${BAM_DIR}"/*.dedup.bam | sort -V)

# PBS_ARRAYID starts at 1, but Bash arrays start at 0.
INDEX=$((PBS_ARRAYID - 1))

BAM="${BAMS[$INDEX]}"
SAMPLE=$(basename "$BAM" .dedup.bam)

echo "Running HaplotypeCaller for sample: ${SAMPLE}"
echo "Input BAM: ${BAM}"
echo "Started at: $(date)"

# HaplotypeCaller in GVCF mode.
#
# -ERC GVCF means:
#   do not make the final VCF yet.
#   instead, make an intermediate GVCF that records both variant
#   and confident non-variant regions.
#
# This is the correct GATK Best Practices approach for joint genotyping.
gatk --java-options "-Xms8g -Xmx32g" HaplotypeCaller \
    -R "$REF" \
    -I "$BAM" \
    -O "${GVCF_DIR}/${SAMPLE}.g.vcf.gz" \
    -ERC GVCF \
    --native-pair-hmm-threads 4 \
    -A ExcessHet \
    -A FisherStrand \
    -A LikelihoodRankSumTest \
    -A InbreedingCoeff \
    -A QualByDepth \
    -A StrandOddsRatio

echo "Finished HaplotypeCaller for ${SAMPLE} at $(date)"

