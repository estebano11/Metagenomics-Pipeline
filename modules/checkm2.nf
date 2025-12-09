// modules/checkm2.nf
// Run CheckM2 on MAGs directory

process RUN_CHECKM2 {
    tag "run_checkm2"
    publishDir "${params.output_dir}/bins/checkm2", mode: 'copy'
    conda 'environment/checkm2.yml'
    cpus params.cpus
    memory '16 GB'
    time '8h'

    input:
    path mags_dir

    output:
    path "checkm2_out", emit: checkm2

    script:
    '''
    set -euo pipefail
    mkdir -p checkm2_out
    checkm2 predict --threads ${task.cpus} --input ${mags_dir} --output-dir checkm2_out || true
    touch checkm2_out/quality_report.tsv
    '''
}

def run_checkm(bins, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/bins/checkm2/checkm2_out")
}
