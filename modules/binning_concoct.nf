// modules/binning_concoct.nf
// Run CONCOCT on MEGAHIT and SPAdes contigs (chunked)

process BINNING_CONCOCT {
    tag "binning_concoct"
    publishDir "${params.output_dir}/bins/concoct", mode: 'copy'
    conda 'environment/concoct.yml'
    cpus params.cpus
    memory '32 GB'
    time '12h'

    input:
    path megahit_fasta optional true
    path spades_fasta optional true

    output:
    path "concoct_out", emit: concoct

    script:
    '''
    set -euo pipefail
    mkdir -p concoct_out

    # Megahit
    if [ -s ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa ]; then
        cut_up_fasta.py ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa -c 10000 -o 0 --merge_last -b megahit_contigs_10K.bed > megahit_contigs_10K.fa
        concoct_coverage_table.py megahit_contigs_10K.bed ${params.output_dir}/coverage/megahit/*sorted.bam > megahit_coverage_table.tsv || true
        concoct --composition_file megahit_contigs_10K.fa --coverage_file megahit_coverage_table.tsv --length_threshold ${params.min_contig_len} --threads ${task.cpus} -b .
        extract_fasta_bins.pl megahit_clustering_gt1500.csv megahit_contigs_10K.fa || true
        mkdir -p concoct_out/megahit; mv CONCOCT*fna concoct_out/megahit/ || true
    fi

    # Spades
    if [ -s ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta ]; then
        cut_up_fasta.py ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta -c 10000 -o 0 --merge_last -b spades_contigs_10K.bed > spades_contigs_10K.fa
        concoct_coverage_table.py spades_contigs_10K.bed ${params.output_dir}/coverage/spades/*sorted.bam > spades_coverage_table.tsv || true
        concoct --composition_file spades_contigs_10K.fa --coverage_file spades_coverage_table.tsv --length_threshold ${params.min_contig_len} --threads ${task.cpus} -b .
        extract_fasta_bins.pl spades_clustering_gt1500.csv spades_contigs_10K.fa || true
        mkdir -p concoct_out/spades; mv CONCOCT*fna concoct_out/spades/ || true
    fi

    touch concoct_out/.done
    '''
}

def binning_concoct(assemblies=null, coverage=null, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/bins/concoct/concoct_out")
}
