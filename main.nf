nextflow.enable.dsl=2

params.input_dir      = ""
params.output_dir     = "results"
params.run_assembly   = true
params.assembler      = "both"          // megahit | metaspades | both
params.run_binning    = true
params.binning_tools  = "all"           // metabat2 | maxbin2 | concoct | vamb | all
params.run_taxonomy   = false
params.cpus           = 4
params.min_contig_len = 1500

// ---- Validate ----
if (!params.input_dir) {
    exit 1, "ERROR: --input_dir must be specified"
}

include { check_reads } from './modules/check_reads.nf'
include { assembly_megahit } from './modules/assembly_megahit.nf'
include { assembly_metaspades } from './modules/assembly_metaspades.nf'
include { calculate_coverage } from './modules/coverage.nf'
include { binning_metabat2 } from './modules/binning_metabat2.nf'
include { binning_concoct } from './modules/binning_concoct.nf'
include { binning_maxbin2 } from './modules/binning_maxbin2.nf'
include { binning_vamb } from './modules/binning_vamb.nf'
include { run_checkm } from './modules/checkm2.nf'
include { run_dereplication } from './modules/dereplication_drep.nf'
include { run_taxonomy } from './modules/taxonomy_gtdbtk.nf'

workflow {

    reads = check_reads(input_dir: params.input_dir)

    if (params.run_assembly) {
        assemblies = Channel.empty()
        if (params.assembler in ['megahit', 'both'])
            assemblies = assemblies.mix( assembly_megahit(reads, params.output_dir, params.min_contig_len) )
        if (params.assembler in ['metaspades', 'both'])
            assemblies = assemblies.mix( assembly_metaspades(reads, params.output_dir) )
        coverage = calculate_coverage(assemblies, params.output_dir)
    } else {
        log.warn "Skipping assembly step"
        assemblies = Channel.empty()
        coverage   = Channel.empty()
    }

    if (params.run_binning) {
        all_bins = Channel.empty()
        if (params.binning_tools in ['metabat2', 'all'])
            all_bins = all_bins.mix( binning_metabat2(assemblies, coverage, params.output_dir) )
        if (params.binning_tools in ['concoct', 'all'])
            all_bins = all_bins.mix( binning_concoct(assemblies, coverage, params.output_dir) )
        if (params.binning_tools in ['maxbin2', 'all'])
            all_bins = all_bins.mix( binning_maxbin2(assemblies, coverage, params.output_dir) )
        if (params.binning_tools in ['vamb', 'all'])
            all_bins = all_bins.mix( binning_vamb(assemblies, coverage, params.output_dir) )

        qc = run_checkm(all_bins, params.output_dir)
        derep = run_dereplication(qc, params.output_dir)
    }

    if (params.run_taxonomy) {
        if (!params.run_binning)
            exit 1, "ERROR: taxonomy requires binning"
        run_taxonomy(derep, params.output_dir)
    }
}
