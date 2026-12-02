## Repository contents

Genome annotation was performed using the [NCBI Eukaryotic Genome
Annotation Pipeline (EGAPx)](https://github.com/ncbi/egapx) v0.5.0 in
offline mode on the University of Washington's Hyak (Klone)
high-performance computing cluster using SLURM and
Singularity/Apptainer.

### Workflow and scripts

Scripts and associated files are listed below in workflow order.

1. **Environment setup**
   - [`setup.txt`](setup.txt): Initial working directory and EGAPx
     container setup.

2. **Genome contamination screening**
   - [`slurm_fcsgx.sh`](slurm_fcsgx.sh): Screen the reference genome
     assembly for foreign contamination using
     [NCBI FCS-GX](https://github.com/ncbi/fcs) v0.5.5
     (database build 2023-01-24).
   - [`gx/`](gx/): FCS-GX screening reports, taxonomy results,
     and list of contaminant contigs.
   - [`fcsgx.out`](fcsgx.out): FCS-GX execution log.
   - [`slurm_clean.sh`](slurm_clean.sh): Remove contaminant
     sequences identified by FCS-GX using samtools and generate
     a cleaned, compressed genome FASTA for annotation.

3. **RNA-seq sample selection**
   - [`sample_selection/sample_selection.Rmd`](sample_selection/sample_selection.Rmd):
     R Markdown notebook documenting RNA-seq library selection
     across species, tissues, life stages, and experimental treatments.
   - [`sample_selection/`](sample_selection/): Sample metadata,
     sequencing statistics, and other input files used for
     RNA-seq sample selection.
   - [`rnaseq_sets.txt`](rnaseq_sets.txt): List of 60 paired-end
     RNA-seq libraries supplied to EGAPx, including 47 in-house
     libraries and 13 publicly available SRA libraries.

4. **EGAPx configuration and offline preparation**
   - [`snow.yaml`](snow.yaml): EGAPx configuration file specifying
     the cleaned reference genome, RNA-seq inputs, NCBI taxonomy
     ID (41210), locus tag prefix (egapxlhs), and annotation parameters.
   - [`slurm_prep_egapx_offline_mode.sh`](slurm_prep_egapx_offline_mode.sh):
     Download and cache files required to run EGAPx in offline mode.
   - [`prep_egapx_offline_mode.out`](prep_egapx_offline_mode.out):
     Offline preparation log.

5. **Structural genome annotation**
   - [`slurm_egapx.sh`](slurm_egapx.sh): SLURM batch script for
     executing EGAPx v0.5.0 in offline mode using support data
     release egapxsupportdata_20251017.
   - [`run_egapx.sh`](run_egapx.sh): Wrapper script called by
     `slurm_egapx.sh` to execute EGAPx within the Singularity
     container.
   - [`out_egapx.out`](out_egapx.out): EGAPx execution log.
   - [`output/`](output/): Structural annotation outputs, statistics,
     evidence summaries, and validation reports.

6. **Functional annotation**
   - Predicted protein sequences were functionally annotated using
     [eggNOG-mapper](https://github.com/eggnogdb/eggnog-mapper)
     through [Galaxy](https://usegalaxy.org/).
   - [`eggnog/`](eggnog/): Functional annotations, including
     orthologous groups, functional descriptions, gene symbols,
     Gene Ontology (GO) terms, KEGG orthologues, and Pfam domains.
   - [`R/`](R/): R-formatted annotation resource for downstream analyses.

7. **Annotation quality assessment**
   - Assembly and gene model statistics were independently calculated
     from the genome assembly index and EGAPx GFF3 annotation and
     compared with the statistics reported by EGAPx.
   - Genome and protein completeness were independently assessed using
     [BUSCO](https://busco.ezlab.org/) v6.0.0 against the
     arthropoda_odb10 lineage dataset (1,013 markers).
   - Protein-mode BUSCO was performed using both the complete predicted
     protein set and the longest protein isoform per gene.

Additional methodological details are available in
[`methods.txt`](methods.txt).

### Script execution order

The primary SLURM scripts were executed in the following order,
with RNA-seq sample selection and configuration completed prior
to EGAPx offline preparation:

1. `sbatch slurm_fcsgx.sh`
2. `sbatch slurm_clean.sh`
3. Select RNA-seq libraries using `sample_selection/sample_selection.Rmd`
   and prepare `rnaseq_sets.txt` and `snow.yaml`.
4. `sbatch slurm_prep_egapx_offline_mode.sh`
5. `sbatch slurm_egapx.sh`

Each SLURM job should complete successfully before submitting
the next dependent job. Functional annotation using eggNOG-mapper
and independent BUSCO assessments were performed after EGAPx completed.

The scripts contain file paths, software environments, and SLURM
resource allocations specific to UW Hyak. Input and working directory
paths should be updated for execution in other computing environments.

NOTE: This was run on the /scrubbed/ directory on Klone, but subsequently
moved to the /gscratch/ for storage.  Therefore, some of the paths reference
/scrubbed/ while others reference /gscratch/.  

## Annotation results

### Reference genome and contamination screening

The published snow crab (*Chionoecetes opilio*) genome assembly
[GCA_016584305.1](https://www.ncbi.nlm.nih.gov/datasets/genome/GCA_016584305.1/)
(ASM1658430v1; BioProject PRJNA602365) was used as the reference
for annotation.

FCS-GX screening identified one 24,788-bp contig
(JACEEZ010008220.1) as molluscan contamination, with a top hit
to *Gigantopelta aegis*. This contig was excluded from the local
genome assembly used for annotation. No other sequences were
altered or trimmed.

| Assembly metric | Value |
| --- | ---: |
| Original number of scaffolds | 26,514 |
| Contaminant contigs removed | 1 |
| Contaminant sequence removed | 24,788 bp |
| Scaffolds retained | 26,513 |
| Cleaned assembly length | 2,002.9 Mb |
| Scaffold N50 | 208.1 kb |
| Scaffold L50 | 2,470 |
| Scaffold N90 | 31.4 kb |
| Longest scaffold | 2.54 Mb |
| GC content (excluding N bases) | 42.15% |
| Gap (N) fraction | 0.85% |
| Repeat-masked fraction (WindowMasker) | 56.92% |

Contamination screening results are available in [`gx/`](gx/).

### Structural annotation

Structural annotation was performed using EGAPx v0.5.0
with support data release egapxsupportdata_20251017, using
miniprot for protein alignment and enabling the cmsearch and
tRNAscan-SE modules for non-coding RNA prediction. Repeat
masking was performed internally using WindowMasker.

The EGAPx annotation (GB_2026_03_13) comprises 31,371 gene loci,
including 21,008 protein-coding genes, 7,123 non-coding RNA genes,
and 3,118 pseudogenes. Of the 34,180 predicted mRNA transcripts,
82.7% are fully supported by aligned evidence.

The protein-coding gene count is within 3.4% of the original
submitter annotation accompanying the reference genome
(21,739 protein-coding genes). The EGAPx annotation additionally
provides non-coding RNA and pseudogene models, evidence-support
attributes, and functional annotations.

| Annotation feature | Count |
| --- | ---: |
| Total gene loci | 31,371 |
| Protein-coding genes | 21,008 |
| Non-coding RNA genes | 7,123 |
| Pseudogenes | 3,118 |
| &nbsp;&nbsp; Non-transcribed pseudogenes | 2,859 |
| &nbsp;&nbsp; Transcribed pseudogenes | 259 |
| Other genes | 122 |
| Genes with transcript variants | 6,255 |
| mRNA transcripts | 34,180 |
| Non-coding RNA transcripts | 10,896 |
| Pseudogene transcripts | 3,267 |
| Coding sequences (CDS) | 34,180 |
| Scaffolds containing at least one gene | 8,236 (31.1%) |

#### Gene model characteristics

| Metric | Value |
| --- | ---: |
| Mean mRNA transcripts per protein-coding gene | 1.63 |
| Median transcripts per gene | 1 |
| Maximum transcripts per gene | 50 |
| Median exons per transcript | 6 |
| Mean exons per transcript | 7.67 |
| Maximum exons per transcript | 111 |
| Median gene span | 8,418 bp |
| Median CDS length | 1,146 bp |
| Assembly length represented by gene-containing scaffolds | 73.8% |

#### Evidence support and gene model quality

| mRNA model characteristic | Count | Percentage |
| --- | ---: | ---: |
| Total mRNA models | 34,180 | 100% |
| Fully supported by aligned evidence | 28,264 | 82.7% |
| Greater than 5% ab initio sequence | 3,108 | 9.1% |
| Structurally corrected | 3,470 | 10.2% |
| Frameshift corrections | 3,434 | 10.0% |
| Premature stop codons | 88 | 0.3% |
| Partial models | 1,289 | 3.8% |

Evidence-support and correction categories are not mutually exclusive.
Models requiring structural corrections or containing premature stop
codons should be interpreted with caution in analyses requiring
precise coding sequences or gene boundaries.

Detailed annotation statistics are available in
[`output/stats/feature_counts.txt`](output/stats/feature_counts.txt)
and [`output/GNOMON/`](output/GNOMON/).

#### Non-coding RNA annotation

The annotation includes 10,896 non-coding RNA transcripts
representing 7,123 non-coding RNA gene loci.

| Non-coding RNA class | Transcripts |
| --- | ---: |
| Long non-coding RNA (lncRNA) | 7,445 |
| Miscellaneous RNA (misc_RNA) | 1,697 |
| Transfer RNA (tRNA) | 1,267 |
| Small nuclear RNA (snRNA) | 371 |
| Small nucleolar RNA (snoRNA) | 71 |
| Ribosomal RNA (rRNA) | 44 |
| Small Cajal body-specific RNA (scaRNA) | 1 |
| **Total** | **10,896** |

### Structural annotation files

The following structural annotation files and associated metadata
are available directly in this GitHub repository.

| File | Description |
| --- | --- |
| [`complete.cds.fna`](output/complete.cds.fna) | Predicted coding sequences (nucleotide FASTA) |
| [`complete.proteins.faa`](output/complete.proteins.faa) | Predicted protein sequences (amino acid FASTA) |
| [`annotation_data.cmt`](output/annotation_data.cmt) | Annotation metadata |
| [`sra_metadata.dat`](output/sra_metadata.dat) | RNA-seq evidence metadata |

Additional structural annotation files generated by EGAPx include:

| File | Description |
| --- | --- |
| `complete.genomic.gff` | Genome annotation in GFF3 format |
| `complete.genomic.gtf` | Genome annotation in GTF format |
| `complete.genomic.fna` | Genome assembly exported by EGAPx |
| `complete.transcripts.fna` | Predicted transcript sequences |
| `annotated_genome.asn` | Annotated genome in NCBI ASN format |

These additional files exceed GitHub's file size limit and
are available separately (see Data availability below).

### Functional annotation

Functional annotation of the 34,180 predicted protein sequences
was performed using eggNOG-mapper against the eggNOG orthology
database.

Orthologous groups were assigned to 25,645 predicted proteins
(75.0%), representing 15,376 of the 21,008 protein-coding
genes (73.2%).

| Functional annotation | Number | Percentage |
| --- | ---: | ---: |
| Proteins assigned to eggNOG orthologous groups | 25,645 | 75.0% |
| Proteins assigned Pfam domains | 23,963 | 70.1% |
| Proteins assigned Gene Ontology (GO) terms | 18,953 | 55.5% |
| Proteins assigned gene symbols | — | 50.2% |
| Proteins assigned KEGG orthologues | 16,659 | 48.7% |
| Proteins assigned EC numbers | — | 17.4% |
| Protein-coding genes represented by eggNOG orthogroup assignments | 15,376 | 73.2% |

Percentages are relative to the complete predicted protein set
(34,180 proteins), except the final row, which is relative to
the number of protein-coding genes (21,008). Individual genes
may be represented by multiple protein isoforms.

Among the 24,203 proteins assigned a COG functional category,
the most prevalent categories were:

| COG category | Description | Percentage |
| --- | --- | ---: |
| S | Function unknown | 28.8% |
| T | Signal transduction mechanisms | 16.2% |
| O | Post-translational modification, protein turnover, chaperones | 9.0% |

#### Functional annotation files

| File | Description |
| --- | --- |
| [`complete.proteins.eggnog.annotations.tabular`](eggnog/complete.proteins.eggnog.annotations.tabular) | Functional annotations, orthologous groups, functional descriptions, gene symbols, GO terms, KEGG orthologues, EC numbers, and Pfam domains |
| [`complete.proteins.eggnog.orthologs.tabular`](eggnog/complete.proteins.eggnog.orthologs.tabular) | Orthology assignments |
| [`R/snow.annot.egapx`](R/snow.annot.egapx) | R annotation resource for downstream analyses |

### Annotation quality assessment

#### BUSCO completeness

Genome and annotation completeness were independently assessed
using BUSCO v6.0.0 against the arthropoda_odb10 lineage dataset
(1,013 conserved orthologous markers).

The BUSCO module included in the original EGAPx run terminated
with a configuration error. BUSCO was therefore rerun independently
in genome mode using the cleaned assembly and in protein mode
using the predicted protein sequences.

Protein-mode assessments were performed using both the longest
protein isoform per protein-coding gene (21,008 sequences) and
the complete set of predicted protein isoforms (34,180 sequences).

| BUSCO category | Cleaned genome | Longest protein isoform per gene |
| --- | ---: | ---: |
| Complete (C) | 95.7% | 95.1% |
| Complete single-copy (S) | 94.6% | 93.7% |
| Complete duplicated (D) | 1.1% | 1.4% |
| Fragmented (F) | 0.8% | 2.1% |
| Missing (M) | 3.6% | 2.9% |
| Total BUSCO markers | 1,013 | 1,013 |

Percentages may not sum to 100% due to rounding.

The longest-isoform protein set is the primary measure of
annotation completeness. Its completeness (95.1%) is similar
to that of the cleaned genome assembly (95.7%), indicating
that the annotation captures most of the conserved gene space
represented in the assembly.

Analysis of all 34,180 predicted protein isoforms yielded
95.7% complete BUSCOs, including 70.5% single-copy and
25.2% duplicated BUSCOs. The higher duplication percentage
reflects the inclusion of alternative protein isoforms and
should not be interpreted as evidence of genomic duplication.

Of the 1,013 BUSCO markers:

- 11 (1.1%) were missing from both genome- and protein-mode assessments.
- 18 (1.8%) were detected in genome mode but missing in the
  longest-isoform protein assessment.
- 25 were recovered by the EGAPx annotation but not by the
  genome-mode assessment.

#### Quality assessment files

- [`output/busco/`](output/busco/): Logs and files from the original
  EGAPx BUSCO module, which did not complete successfully.
- Independent BUSCO v6.0.0 results: [ADD PATH WHEN UPLOADED]
- [`output/GNOMON/`](output/GNOMON/): Gene prediction quality
  reports, evidence summaries, and contamination reports.
- [`output/stats/`](output/stats/): Annotation feature counts,
  feature statistics, and genome masking statistics.
- [`output/validated/`](output/validated/): Annotation validation
  reports.

### Considerations for downstream analyses

- The reference genome is a scaffold-level assembly derived from
  a single male snow crab collected in the East Sea, Korea.
  It does not capture structural or sequence variation among
  geographically distinct snow crab populations.
- Gene model completeness is high, but the underlying genome
  assembly contains potential sequence errors. Genome-mode BUSCO
  identified internal stop codons in 306 of 969 complete matches
  (31.6%), and EGAPx applied frameshift corrections to 3,434
  mRNA models. Coding sequences at loci of particular interest
  should be verified against supporting transcriptomic evidence.
- Pseudogene models should be considered provisional. Of the
  3,267 predicted pseudogene transcripts, 1,093 were fully
  supported by aligned evidence.
- Functional annotations are inferred from orthology rather than
  experimentally validated in snow crab.
- Repeat masking was performed using WindowMasker. Repeat-family
  identification and classification were not performed.
- The GFF3 does not contain explicit UTR features.

### Data availability

This GitHub repository contains annotation scripts, documentation,
configuration files, RNA-seq sample selection data, functional
annotations, predicted coding and protein sequences, and annotation
quality assessment reports.

The complete structural and functional annotation dataset, including
files exceeding GitHub's file size limit, is currently available at:

https://gannet.fish.washington.edu/seashell/snow_annotation/

A permanent, DOI-linked archive of the annotation dataset will
be available through:

[ADD ZENODO DOI WHEN FINALIZED]

The complete annotation dataset includes the cleaned reference genome,
GFF3 and GTF annotation files, predicted transcript, coding and protein
sequences, eggNOG functional annotations, and annotation quality
assessment reports.

The original reference genome assembly is publicly available from
[NCBI GenBank (GCA_016584305.1)](https://www.ncbi.nlm.nih.gov/datasets/genome/GCA_016584305.1/)
under [BioProject PRJNA602365](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA602365).

Structural annotation was supported by 60 paired-end RNA-seq
FASTQ sets representing 55 RNA-seq libraries, including 42
in-house libraries and 13 previously publicly available libraries.
Five juvenile snow crab libraries were each represented by two
paired-end FASTQ sets.

RNA-seq data generated in-house have been deposited in the
NCBI Sequence Read Archive (SRA) under the following BioProjects:

- [PRJNA1419231](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1419231):
  Juvenile snow crab gene expression in response to ocean acidification.
- [PRJNA1427894](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1427894):
  Tanner crab cuticle gene expression in ocean acidification.
- [PRJNA1427918](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1427918):
  Chionoecetes spp. comparison in response to ocean acidification.
- [PRJNA1427920](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1427920):
  Snow crab female reproduction in ocean acidification and temperature treatments.
- [PRJNA1428239](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1428239):
  Tanner crab selection in ocean acidification.

Individual SRA accessions, FASTQ filename prefixes, and corresponding
EGAPx input identifiers are provided in
[`rnaseq_sets_SRA.csv`](rnaseq_sets_SRA.csv).

All RNA-seq libraries used for annotation have been deposited in SRA.
Some datasets are scheduled for public release on April 1, 2027.
