// modules/binning_maxbin2.nf
// Run MaxBin2 using abundance files produced from pileup.sh

process BINNING_MAXBIN2 {
    tag "binning_maxbin2"
    publishDir "${params.output_dir}/bins/maxbin2", mode: 'copy'
    conda 'environment/maxbin2.yml'
    cpus params.cpus
    memory '16 GB'
    time '12h'

    input:
    path megahit_fasta optional true
    path spades_fasta optional true

    output:
    path "maxbin2_out", emit: maxbin2

    script:
    '''
    set -euo pipefail
    mkdir -p maxbin2_out

    # Prepare megahit abundance files (pileup.sh assumed available)
    if [ -d ${params.output_dir}/coverage/megahit ]; then
        mkdir -p maxbin2_out/megahit
        for f in ${params.output_dir}/coverage/megahit/*sorted.bam; do filename=${f/*\//}; pileup.sh in=$f out=maxbin2_out/megahit/${filename/.sorted.bam/.txt} || true; done
        pushd maxbin2_out || true
        ls megahit*txt > megahit_coverage_file_list.txt || true
        popd
        run_MaxBin.pl -contig ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa -abund_list maxbin2_out/megahit/megahit_coverage_file_list.txt -min_contig_length ${params.min_contig_len} -max_iteration 50 -thread ${task.cpus} -out maxbin2_out/megahit || true
    fi

    # Spades
    if [ -d ${params.output_dir}/coverage/spades ]; then
        mkdir -p maxbin2_out/spades
        for f in ${params.output_dir}/coverage/spades/*sorted.bam; do filename=${f/*\//}; pileup.sh in=$f out=maxbin2_out/spades/${filename/.sorted.bam/.txt} || true; done
        pushd maxbin2_out || true
        ls spades*txt > spades_coverage_file_list.txt || true
        popd
        run_MaxBin.pl -contig ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta -abund_list maxbin2_out/spades/spades_coverage_file_list.txt -min_contig_length ${params.min_contig_len} -max_iteration 50 -thread ${task.cpus} -out maxbin2_out/spades || true
    fi

    touch maxbin2_out/.done
    '''
}

def binning_maxbin2(assemblies=null, coverage=null, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/bins/maxbin2/maxbin2_out")
}
