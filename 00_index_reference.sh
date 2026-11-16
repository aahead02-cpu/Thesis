
#!/bin/bash
#PBS -V
#PBS -N 00_index_PodSic_reference
#PBS -l nodes=1:ppn=4,mem=64gb,walltime=08:00:00
#PBS -q batch
#PBS -j oe
#PBS -o /usr/scratch/userdata/ahead/siculus/out/00_index_PodSic_hap1_reference.log

set -euo pipefail
cd "$PBS_O_WORKDIR"
source ~/miniconda3/etc/profile.d/conda.sh
conda activate genomics

# make sure log/output directory exists
mkdir -p /usr/scratch/userdata/ahead/siculus/out

bwa-mem2 index /usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna
samtools faidx /usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna
gatk CreateSequenceDictionary -R /usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna -O /usr/scratch/userdata/ahead/siculus/hap1/GCA_964188175.1_rPodSic1.hap1.1_genomic.fna.dict

