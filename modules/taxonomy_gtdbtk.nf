// modules/taxonomy_gtdbtk.nf
// Run GTDB-Tk classification on final genomes

process RUN_GTDBTK {
    tag "run_gtdbtk"
    publishDir "${params.output_dir}/taxonomy", mode: 'copy'
    conda 'environment/gtdbtk.yml'
    cpus params.cpus
    memory '16 GB'
    time '8h'

    input:
    path final_genomes_dir

    output:
    path "gtdbtk_out", emit: gtdbtk

    script:
    '''
    set -euo pipefail
    mkdir -p gtdbtk_out
    gtdbtk classify_wf --genome_dir ${final_genomes_dir} --out_dir gtdbtk_out --cpus ${task.cpus} || true
    touch gtdbtk_out/.done
    '''
}

def run_taxonomy(derep_out, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/taxonomy/gtdbtk_out")
}
