// modules/binning_vamb.nf
// Run VAMB on assemblies using jgi contig depth files

process BINNING_VAMB {
    tag "binning_vamb"
    publishDir "${params.output_dir}/bins/vamb", mode: 'copy'
    conda 'environment/vamb.yml'
    cpus params.cpus
    memory '32 GB'
    time '12h'

    input:
    path megahit_fasta optional true
    path spades_fasta optional true

    output:
    path "vamb_out", emit: vamb

    script:
    '''
    set -euo pipefail
    mkdir -p vamb_out

    if [ -s ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa ]; then
        vamb --fasta ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa --jgi ${params.output_dir}/bins/metabat2/megahit/contig_depth_megahit.txt --minfasta ${params.min_contig_len} --outdir vamb_out/megahit || true
    fi

    if [ -s ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta ]; then
        vamb --fasta ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta --jgi ${params.output_dir}/bins/metabat2/spades/contig_depth_spades.txt --minfasta ${params.min_contig_len} --outdir vamb_out/spades || true
    fi

    touch vamb_out/.done
    '''
}

def binning_vamb(assemblies=null, coverage=null, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/bins/vamb/vamb_out")
}
