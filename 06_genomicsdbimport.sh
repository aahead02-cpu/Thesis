#!/bin/bash
#PBS -V
#PBS -N 06_genomicsdbimport
#PBS -l nodes=1:ppn=1,walltime=500:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/thesis_genome/06_genomicsdbimport.log

set -euo pipefail

source /home/ahead/miniconda3/etc/profile.d/conda.sh
conda activate genomics

REF="/usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna"

SAMPLE_MAP="/usr/scratch/userdata/ahead/thesis_genome/sample_map/sample_map.txt"

SHARDS_DIR="/usr/scratch/userdata/ahead/thesis_genome/split_intervals_genomicsdb/shards"

GENOMICSDB_DIR="/usr/scratch/userdata/ahead/thesis_genome/genomicsdb_workspaces"

TMP_DIR="/usr/scratch/userdata/ahead/thesis_genome/genomicsdb_tmp"

mkdir -p "$GENOMICSDB_DIR" "$TMP_DIR"

# Get the interval file for this array task.
# PBS_ARRAYID 1 gets line 1, PBS_ARRAYID 2 gets line 2, etc.
INTERVAL_FILE=$(sed -n "${PBS_ARRAYID}p" "${SHARDS_DIR}/intervals.list")

# Give each workspace a unique name based on the array ID.
WORKSPACE="${GENOMICSDB_DIR}/shard_${PBS_ARRAYID}"

echo "Starting GenomicsDBImport"
echo "Array task: ${PBS_ARRAYID}"
echo "Interval file: ${INTERVAL_FILE}"
echo "Workspace: ${WORKSPACE}"
echo "Started at: $(date)"

# Remove existing workspace for this shard.
# GenomicsDBImport will fail if the workspace already exists.
rm -rf "$WORKSPACE"

# GenomicsDBImport combines the per-sample GVCFs into a database format.
#
# It does NOT make the final VCF.
# It prepares the data for joint genotyping.
#
# The same sample map is used for every shard,
# but each task imports only one interval.
gatk --java-options "-Xms4g -Xmx28g" GenomicsDBImport \
    --sample-name-map "$SAMPLE_MAP" \
    --genomicsdb-workspace-path "$WORKSPACE" \
    -L "$INTERVAL_FILE" \
    --tmp-dir "$TMP_DIR" \
    --reader-threads 1

echo "Finished GenomicsDBImport for shard ${PBS_ARRAYID} at $(date)"

