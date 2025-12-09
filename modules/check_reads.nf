// modules/check_reads.nf
// Validate and prepare reads_for_assembly dir

process CHECK_READS {
    tag "check_reads"
    publishDir "${params.output_dir}/reads_for_assembly", mode: 'copy'
    cpus 1
    memory '2 GB'

    input:
    path input_dir

    output:
    path "reads_for_assembly", emit: reads

    script:
    '''
    set -euo pipefail
    mkdir -p reads_for_assembly

    # Check for paired reads
    if [ -z "$(ls -1 ${input_dir}/*_1_paired.fq.gz 2>/dev/null | head -1)" ]; then
        echo "ERROR: No input reads found in ${input_dir} (expected *_1_paired.fq.gz)"
        exit 1
    fi

    # Concatenate files (preserve gz)
    cat ${input_dir}/*_1_paired.fq.gz > reads_for_assembly/R1.fq.gz
    cat ${input_dir}/*_2_paired.fq.gz > reads_for_assembly/R2.fq.gz || true
    cat ${input_dir}/*_unpaired.fq.gz > reads_for_assembly/unpaired.fq.gz || true

    echo "Reads prepared in reads_for_assembly/"
    '''
}

def check_reads(params_map) {
    // returns a channel with the prepared reads directory
    return Channel.fromPath("${params.output_dir}/reads_for_assembly")
}
