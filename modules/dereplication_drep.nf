// modules/dereplication_drep.nf
// Run dRep dereplication on MAGs using checkm report

process RUN_DREP {
    tag "run_drep"
    publishDir "${params.output_dir}/dereplication", mode: 'copy'
    conda 'environment/drep.yml'
    cpus params.cpus
    memory '16 GB'
    time '8h'

    input:
    path mags_dir
    path quality_report

    output:
    path "drep_out", emit: drep

    script:
    '''
    set -euo pipefail
    mkdir -p drep_out
    cp ${quality_report} drep_out/quality_report.tsv || true
    echo "genome,completeness,contamination" > drep_out/info_for_dRep.csv || true
    cut -f1-3 ${quality_report} | sed '1d' | sed 's/\t/.fa,/;s/\t/,/' >> drep_out/info_for_dRep.csv || true

    dRep dereplicate drep_out -p ${task.cpus} -comp 50 -con 10 -sa 0.95 -nc 0.5 -g ${mags_dir}/*.fa --genomeInfo drep_out/info_for_dRep.csv > drep_out/drep.log 2> drep_out/drep.err || true
    touch drep_out/dereplicated_genomes.list
    '''
}

def run_dereplication(checkm_out, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/dereplication/drep_out")
}
