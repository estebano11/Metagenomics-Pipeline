# Metagenomics Pipeline (Nextflow DSL2)

This repository contains a modular Nextflow (DSL2) scaffold for a metagenomics pipeline.
The repository is intended as a production-ready starting point that you can adapt to your
environment and tools.

## Features
- Read preprocessing
- Assembly (MEGAHIT, metaSPAdes) - modular
- Coverage calculation (bowtie2 / samtools) - scaffold
- Binning (MetaBAT2, CONCOCT, MaxBin2, VAMB) - scaffold
- Quality assessment (CheckM2) - scaffold
- Dereplication (dRep) - scaffold
- Taxonomy (GTDB-Tk) - scaffold
- Per-tool conda environment files (placeholders)

## Quickstart

1. Install Nextflow: https://www.nextflow.io/
2. Prepare conda (or Docker) environments for tools (the `environment/` folder contains examples).
3. Run:

```bash
nextflow run main.nf --input_dir path/to/filtered_reads --profile standard
```

## Repository layout
See the `modules/` directory for modularized steps you should implement for your data and cluster.

