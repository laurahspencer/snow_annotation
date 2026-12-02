#!/bin/bash
#SBATCH --job-name=snow_egapx
#SBATCH --output=/gscratch/scrubbed/lhs3/snow_annotation/out_egapx.out
#SBATCH --account=srlab
#SBATCH --partition=cpu-g2-mem2x
#SBATCH --nodes=1
#SBATCH --cpus-per-task=24
#SBATCH --time=7-00:00:00
#SBATCH --mem=200G
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=laura.spencer@noaa.gov
#SBATCH --chdir=/gscratch/scrubbed/lhs3/snow_annotation

set -e

# Load Apptainer
module load apptainer

# Run EGAPx wrapper (container already handled inside)
/gscratch/scrubbed/lhs3/snow_annotation/run_egapx.sh \
/gscratch/scrubbed/lhs3/snow_annotation/snow.yaml \
-e singularity \
-w /gscratch/scrubbed/lhs3/snow_annotation/work \
-o /gscratch/scrubbed/lhs3/snow_annotation/output \
-lc /gscratch/scrubbed/lhs3/snow_annotation/local_cache
