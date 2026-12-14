# qiime2-nextflow-metagenomic-pipeline
Nextflow (DSL2) pipeline for 16S amplicon metagenomics taxonomic classification and barplot visualization using QIIME 2.

Overview
This repository contains a modular Nextflow (DSL2) pipeline for end-to-end 16S rRNA amplicon metagenomics analysis using QIIME 2. It covers raw read importing, denoising (supporting both DADA2 and Deblur workflows), taxonomic classification, alpha/beta diversity analysis, and functional pathway prediction.

Repository Structure
metagenomic_pipeline.nf — Main workflow script orchestrating the modular pipeline stages.

nextflow.config — Centralized configuration for input/output paths, CPU/resource allocation, shell error handling (pipefail), and Nextflow execution reports (timeline, report, trace, DAG).

data_importing.nf — Imports raw sequencing reads and sample manifests into QIIME 2 artifacts (.qza).

denoising_dada2.nf — Quality filtering, denoising, chimera removal, and feature table/representative sequence generation using DADA2.

denoising_deblur.nf — Alternative sequence denoising workflow using Deblur.

taxonomic_classification.nf — Assigns taxonomy using pre-trained classifiers (e.g., SILVA / Greengenes via classify-sklearn) and generates taxonomic barplots.

diversity_analysis.nf — Computes phylogenetic trees and core alpha/beta diversity metrics and visualizations.

functional_analysis.nf — Predicts microbial community functional potential (e.g., PICRUSt2 / KEGG pathway profiling).

## Workflow Stages

Raw Reads & Metadata (data_importing.nf)
        │
        ▼
Denoising & ASV/Feature Table Generation (denoising_dada2.nf / denoising_deblur.nf)
        │
        ├──▶ Taxonomic Classification & Barplots (taxonomic_classification.nf)
        ├──▶ Alpha & Beta Diversity Metrics (diversity_analysis.nf)
        └──▶ Functional Pathway Prediction (functional_analysis.nf)


## Prerequisites

**Nextflow** (DSL2 enabled)

**QIIME 2**environment (with qiime and plugins such as dada2, deblur, feature-classifier, diversity, and picrust2 installed)

**Pre-trained Classifier** (e.g., SILVA or Greengenes .qza matching your amplicon primer region)

**How to Run**

Update the input/output paths in nextflow.config (or supply them as -- command-line parameters).

Run the main pipeline:

nextflow run metagenomic_pipeline.nf -c nextflow.config


To resume a pipeline run from cached intermediate steps after modifying parameters or fixing an error:

nextflow run metagenomic_pipeline.nf -c nextflow.config -resume


You can also run individual modules independently when testing specific stages (for example, nextflow run taxonomic_classification.nf).

Notes & Best Practices

Denoising Choice: Use either DADA2 (denoising_dada2.nf) or Deblur (denoising_deblur.nf) consistently for a given study, adjusting truncation lengths based on read quality profiles.

Large Files: Raw .fastq files, trained classifier databases, .qza/.qzv outputs, and Nextflow's work/ directory are excluded from version control to keep the repository lightweight and reproducible.
