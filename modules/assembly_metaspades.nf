// modules/assembly_metaspades.nf
// Run metaSPAdes assembly with provided reads

process ASSEMBLY_METASPADES {
    tag "assembly_metaspades"
    publishDir "${params.output_dir}/assembly/spades", mode: 'copy'
    conda 'environment/spades.yml'
    cpus params.cpus
    memory '64 GB'
    time '48h'

    input:
    path reads_dir

    output:
    path "spades_out", emit: spades

    script:
    '''
    set -euo pipefail
    mkdir -p spades_out
    R1=${reads_dir}/R1.fq.gz
    R2=${reads_dir}/R2.fq.gz
    UNP=${reads_dir}/unpaired.fq.gz

    spades.py --meta -1 ${R1} \
              -2 ${R2} \
              -s ${UNP} \
              -k 21,29,39,49,59,69,79,89,99,111,121,127 \
              -t ${task.cpus} \
              -o spades_out \
              > spades_out/spades.log 2> spades_out/spades.err

    # metaSPAdes output scaffold file usually at spades_out/scaffolds.fasta
    if [ -s spades_out/scaffolds.fasta ]; then
        echo "metaSPAdes produced scaffolds.fasta"
    else
        echo "Warning: scaffolds.fasta not found"
    fi
    '''
}

def assembly_metaspades(reads, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/assembly/spades/spades_out")
}
