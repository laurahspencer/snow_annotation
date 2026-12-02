## Repository contents

Genome annotation was performed using the [NCBI Eukaryotic Genome
Annotation Pipeline (EGAPx)](https://github.com/ncbi/egapx) in offline
mode on the University of Washington's Hyak (Klone) high-performance
computing cluster using SLURM and Singularity/Apptainer.

### Workflow and scripts

Scripts and associated files are listed below in workflow order.

1. **Environment setup**
   - [`setup.txt`](setup.txt): Initial working directory and EGAPx
     container setup.

2. **Genome contamination screening**
   - [`slurm_fcsgx.sh`](slurm_fcsgx.sh): Screen the reference genome
     assembly for foreign contamination using [NCBI FCS-GX](https://github.com/ncbi/fcs).
   - [`gx/`](gx/): FCS-GX screening reports, taxonomy results,
     and lists of contaminant and retained contigs.
   - [`fcsgx.out`](fcsgx.out): FCS-GX execution log.

3. **Genome preprocessing**
   - [`slurm_clean.sh`](slurm_clean.sh): Remove contaminant
     sequences identified by FCS-GX and generate a cleaned,
     compressed genome FASTA for annotation.

4. **RNA-seq sample selection**
   - [`sample_selection/sample_selection.Rmd`](sample_selection/sample_selection.Rmd):
     R Markdown notebook documenting RNA-seq library selection
     across species, tissues, life stages, and experimental treatments.
   - [`sample_selection/`](sample_selection/): Sample metadata,
     sequencing statistics, and other input files used for
     RNA-seq sample selection.
   - [`rnaseq_sets.txt`](rnaseq_sets.txt): List of 60 paired-end
     RNA-seq libraries supplied to EGAPx.

5. **EGAPx configuration and offline preparation**
   - [`snow.yaml`](snow.yaml): EGAPx configuration file specifying
     the cleaned reference genome, RNA-seq inputs, NCBI taxonomy
     ID (41210), locus tag prefix, and annotation parameters.
   - [`slurm_prep_egapx_offline_mode.sh`](slurm_prep_egapx_offline_mode.sh):
     Download and cache files required to run EGAPx in offline mode.
   - [`prep_egapx_offline_mode.out`](prep_egapx_offline_mode.out):
     Offline preparation log.

6. **Genome annotation**
   - [`slurm_egapx.sh`](slurm_egapx.sh): SLURM batch script for
     executing EGAPx in offline mode.
   - [`run_egapx.sh`](run_egapx.sh): Wrapper script called by
     `slurm_egapx.sh` to execute EGAPx within the Singularity
     container.
   - [`out_egapx.out`](out_egapx.out): EGAPx execution log.
   - [`output/`](output/): Genome annotation outputs, statistics,
     and quality assessment reports.

7. **Functional annotation**
   - Predicted protein sequences were functionally annotated using
     [eggNOG-mapper](https://github.com/eggnogdb/eggnog-mapper)
     through [Galaxy](https://usegalaxy.org/).
   - [`eggnog/`](eggnog/): Functional annotations, including Gene
     Ontology (GO) terms and orthology assignments.
   - [`R/`](R/): R-formatted annotation resource for downstream analyses.

### Script execution order

The primary SLURM scripts were executed in the following order,
with RNA-seq sample selection and configuration completed prior
to EGAPx offline preparation:

1. `sbatch slurm_fcsgx.sh`
2. `sbatch slurm_clean.sh`
3. Select RNA-seq libraries and prepare `rnaseq_sets.txt` and `snow.yaml`.
4. `sbatch slurm_prep_egapx_offline_mode.sh`
5. `sbatch slurm_egapx.sh`

Each SLURM job should complete successfully before submitting
the next dependent job. Functional annotation using eggNOG-mapper
was performed after EGAPx completed.

The scripts contain file paths, software environments, and 
SLURM resource allocations specific to UW Hyak.  

## Annotation results

### Genome contamination screening

FCS-GX screening identified one 24,788-bp contig
(JACEEZ010008220.1) as molluscan contamination. This contig was
excluded from the local genome assembly used for annotation.

### Structural annotation

EGAPx predicted 31,371 genes, including 21,008 protein-coding
genes and 7,123 non-coding genes.

| Annotation feature | Count |
| --- | ---: |
| Total genes | 31,371 |
| Protein-coding genes | 21,008 |
| Non-coding genes | 7,123 |
| Non-transcribed pseudogenes | 2,859 |
| Transcribed pseudogenes | 259 |
| Other genes | 122 |
| Genes with transcript variants | 6,255 |
| mRNA transcripts | 34,180 |
| Fully supported mRNA transcripts | 28,264 |
| Non-coding RNA transcripts | 10,896 |
| Coding sequences (CDS) | 34,180 |

Detailed annotation statistics are available in
[`output/stats/feature_counts.txt`](output/stats/feature_counts.txt).

### Structural annotation files

| File | Description |
| --- | --- |
| [`complete.cds.fna`](output/complete.cds.fna) | Predicted coding sequences (nucleotide FASTA) |
| [`complete.proteins.faa`](output/complete.proteins.faa) | Predicted protein sequences (amino acid FASTA) |
| [`annotation_data.cmt`](output/annotation_data.cmt) | Annotation metadata |
| [`sra_metadata.dat`](output/sra_metadata.dat) | RNA-seq evidence metadata |

### Functional annotation files

Functional annotations of predicted protein sequences generated
using eggNOG-mapper are available in the `eggnog/` directory.

| File | Description |
| --- | --- |
| [`complete.proteins.eggnog.annotations.tabular`](eggnog/complete.proteins.eggnog.annotations.tabular) | Functional annotations, including GO terms and functional descriptions |
| [`complete.proteins.eggnog.orthologs.tabular`](eggnog/complete.proteins.eggnog.orthologs.tabular) | Orthology assignments |

### Annotation quality assessment - BUSCO TO BE UPDATED FROM STEVEN'S RERUN 

- [`output/busco/`](output/busco/): BUSCO completeness assessment
  of the annotation.
- [`output/busco/short_summary.txt`](output/busco/short_summary.txt):
  BUSCO summary results.
- [`output/GNOMON/`](output/GNOMON/): Gene prediction quality
  reports, evidence summaries, and contamination reports.
- [`output/stats/`](output/stats/): Annotation feature counts,
  feature statistics, and genome masking statistics.
- [`output/validated/`](output/validated/): Annotation validation
  reports.

### Data availability

This repository contains annotation scripts, documentation,
configuration files, RNA-seq sample selection data, functional
annotations, predicted coding and protein sequences, and
annotation quality assessment reports.

Large files exceeding GitHub's file size limit are not included in this repository. 
These include the reference and cleaned genome assemblies, GFF/GTF annotation
files, transcript FASTA, annotated genome ASN file, and
EGAPx Singularity container.  Please see [ADD ZENODO HERE WHEN FINAL]

The original reference genome assembly is publicly available
from [NCBI (GCA_016584305.1)](https://www.ncbi.nlm.nih.gov/datasets/genome/GCA_016584305.1/).
