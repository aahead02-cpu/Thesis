#!/bin/bash
#PBS -V
#PBS -l nodes=1:ppn=20
#PBS -N siculus_alignment
#PBS -j oe
#PBS -q batch
#PBS -l walltime=500:00:00
#PBS -o /usr/scratch/userdata/ahead/scripts/siculus_alignment.log

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate align_env

cd $PBS_O_WORKDIR

BAM_DIR="/usr/scratch/userdata/ahead/thesis_genome/bam_files"
FLAGSTAT_DIR="/usr/scratch/userdata/ahead/thesis_genome/flagstats"
REF_GENOME="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"
FASTQ_DIR="/usr/scratch/userdata/ahead/thesis_genome/thesis_genome_trimmed"

mkdir -p "$FLAGSTAT_DIR"
mkdir -p "$BAM_DIR"

BWA_THREADS=12
SORT_THREADS=6

for R1 in ${FASTQ_DIR}/*_R1_*.fastq.gz; do

        R2=${R1/_R1_/_R2_}
        BASENAME=$(basename "$R1" .fastq.gz)
        SAMPLE_NAME=${BASENAME%_R1_*}
        RGID="${SAMPLE_NAME}"
        PU=$(echo "$BASENAME" | sed -E 's/.*_(S[0-9]+)_(L[0-9]{3})_.*/\1_\2/')

        echo "========== Starting sample $SAMPLE_NAME at $(date) =========="

        bwa-mem2 mem -t "$BWA_THREADS" -R "@RG\tID:${RGID}\tSM:${SAMPLE_NAME}\tLB:lib1\tPL:illumina\tPU:${PU}" \
    "$REF_GENOME" "$R1" "$R2" | \
        samtools sort -@ "$SORT_THREADS" -m 2G -o "${BAM_DIR}/${SAMPLE_NAME}.sorted.bam"

        echo "========== bam created for $SAMPLE_NAME at $(date) =========="
        # Optional: flagstat QC
        samtools flagstat "${BAM_DIR}/${SAMPLE_NAME}.sorted.bam" > "${FLAGSTAT_DIR}/${SAMPLE_NAME}.flagstat.txt"

done


#note: the flagstats here are jjst to see basic alignment stats. it is generally not the reported stats (those are the markduplicates flagstats)

