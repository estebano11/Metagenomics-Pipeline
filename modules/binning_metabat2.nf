// modules/binning_metabat2.nf
// Run MetaBAT2 using depth files and contigs

process BINNING_METABAT2 {
    tag "binning_metabat2"
    publishDir "${params.output_dir}/bins/metabat2", mode: 'copy'
    conda 'environment/metabat2.yml'
    cpus params.cpus
    memory '16 GB'
    time '12h'

    input:
    path megahit_fasta optional true
    path spades_fasta optional true

    output:
    path "metabat2_out", emit: metabat2

    script:
    '''
    set -euo pipefail
    mkdir -p metabat2_out

    # Megahit
    if [ -s ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa ]; then
        mkdir -p metabat2_out/megahit
        jgi_summarize_bam_contig_depths --outputDepth metabat2_out/megahit/contig_depth_megahit.txt ${params.output_dir}/coverage/megahit/*sorted.bam || true
        metabat2 -i ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa \
                 -a metabat2_out/megahit/contig_depth_megahit.txt \
                 -o metabat2_out/megahit/metabat2 -t ${task.cpus}
    fi

    # Spades
    if [ -s ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta ]; then
        mkdir -p metabat2_out/spades
        jgi_summarize_bam_contig_depths --outputDepth metabat2_out/spades/contig_depth_spades.txt ${params.output_dir}/coverage/spades/*sorted.bam || true
        metabat2 -i ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta \
                 -a metabat2_out/spades/contig_depth_spades.txt \
                 -o metabat2_out/spades/metabat2 -t ${task.cpus}
    fi

    touch metabat2_out/.done
    '''
}

def binning_metabat2(assemblies=null, coverage=null, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/bins/metabat2/metabat2_out")
}
