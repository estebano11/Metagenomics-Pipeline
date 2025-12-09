// modules/coverage.nf
// Calculate coverage using bowtie2 and samtools for megahit and spades assemblies

process CALCULATE_COVERAGE {
    tag "calculate_coverage"
    publishDir "${params.output_dir}/coverage", mode: 'copy'
    conda 'environment/bowtie2.yml'
    cpus params.cpus
    memory '16 GB'
    time '12h'

    input:
    path reads_dir

    output:
    path "coverage_out", emit: coverage

    script:
    '''
    set -euo pipefail
    mkdir -p coverage_out/megahit
    mkdir -p coverage_out/spades

    reads_dir="${reads_dir}"
    readsPattern="${params.input_dir}"

    # ----- MEGAHIT -----
    if [ -s ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa ]; then
        cp ${params.output_dir}/assembly/megahit/megahit_out/final.contigs.fa coverage_out/megahit/final.contigs.fa
        cd coverage_out/megahit
        bowtie2-build -@ ${task.cpus} final.contigs.fa assembly.index
        for f in ${params.input_dir}/*_1_paired.fq.gz; do
            r=${f/_1_paired.fq.gz/_2_paired.fq.gz}
            uf=${f/_1_paired.fq.gz/_1_unpaired.fq.gz}
            ur=${f/_1_paired.fq.gz/_2_unpaired.fq.gz}
            sampleDir=${f##*/}
            sampleName=${sampleDir%_*}
            bowtie2 -q -1 $f -2 $r -U $uf,$ur -x assembly.index -p ${task.cpus} -S ${sampleName}.sam                     > ${sampleName}.log 2> ${sampleName}.log2
        done

        for f in *.sam; do samtools view -@ ${task.cpus} $f -b > ${f/.sam/.bam}; done
        for f in *.bam; do samtools sort -@ ${task.cpus} $f -o ${f/.bam/.sorted.bam}; done
        for f in *.sorted.bam; do samtools index -@ ${task.cpus} $f ${f/.sorted.bam/.sorted.bam.bai} || true; done
        cd ../../
    else
        echo "No megahit contigs found; skipping megahit coverage"
    fi

    # ----- SPADES -----
    if [ -s ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta ]; then
        cp ${params.output_dir}/assembly/spades/spades_out/scaffolds.fasta coverage_out/spades/scaffolds.fasta
        cd coverage_out/spades
        bowtie2-build -@ ${task.cpus} scaffolds.fasta assembly.index
        for f in ${params.input_dir}/*_1_paired.fq.gz; do
            r=${f/_1_paired.fq.gz/_2_paired.fq.gz}
            uf=${f/_1_paired.fq.gz/_1_unpaired.fq.gz}
            ur=${f/_1_paired.fq.gz/_2_unpaired.fq.gz}
            sampleDir=${f##*/}
            sampleName=${sampleDir%_*}
            bowtie2 -q -1 $f -2 $r -U $uf,$ur -x assembly.index -p ${task.cpus} -S ${sampleName}.sam                     > ${sampleName}.log 2> ${sampleName}.log2
        done

        for f in *.sam; do samtools view -@ ${task.cpus} $f -b > ${f/.sam/.bam}; done
        for f in *.bam; do samtools sort -@ ${task.cpus} $f -o ${f/.bam/.sorted.bam}; done
        for f in *.sorted.bam; do samtools index -@ ${task.cpus} $f ${f/.sorted.bam/.sorted.bam.bai} || true; done
        cd ../../
    else
        echo "No spades scaffolds found; skipping spades coverage"
    fi

    mkdir -p coverage_out
    touch coverage_out/.done
    '''
}

def calculate_coverage(reads, output_dir=null) {
    return Channel.fromPath("${params.output_dir}/coverage/coverage_out")
}
