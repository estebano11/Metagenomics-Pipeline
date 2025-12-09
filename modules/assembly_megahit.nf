// modules/assembly_megahit.nf
// Run MEGAHIT assembly with provided reads

process ASSEMBLY_MEGAHIT {
    tag "assembly_megahit"
    publishDir "${params.output_dir}/assembly/megahit", mode: 'copy'
    conda 'environment/megahit.yml'
    cpus params.cpus
    memory '32 GB'
    time '24h'

    input:
    path reads_dir

    output:
    path "megahit_out", emit: megahit

    script:
    '''
    set -euo pipefail
    mkdir -p megahit_out
    # input reads are expected inside reads_dir (R1.fq.gz, R2.fq.gz, unpaired.fq.gz)
    R1=${reads_dir}/R1.fq.gz
    R2=${reads_dir}/R2.fq.gz
    UNP=${reads_dir}/unpaired.fq.gz

    megahit -1 ${R1} \
            -2 ${R2} \
            -r ${UNP} \
            --presets meta-sensitive \
            --min-contig-len ${params.min_contig_len} \
            -t ${task.cpus} \
            -o megahit_out \
            > megahit_out/megahit.log 2> megahit_out/megahit.err

    # Ensure final contigs path is present (megahit produces final.contigs.fa under output)
    if [ -s megahit_out/final.contigs.fa ]; then
        echo "MEGAHIT produced final.contigs.fa"
    else
        echo "Warning: final.contigs.fa not found in megahit_out"
    fi

    '''
}

def assembly_megahit(reads, output_dir=null, min_contig_len=null) {
    return Channel.fromPath("${params.output_dir}/assembly/megahit/megahit_out")
}
