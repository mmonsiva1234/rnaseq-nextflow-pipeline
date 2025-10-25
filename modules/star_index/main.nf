#!/usr/bin/env nextflow

process STAR_INDEX {
    label 'process_high'
    container 'ghcr.io/bf528/star:latest'
    publishDir "${params.results}/star_index", mode: 'copy'

    input:
    path genome_fasta
    path gtf_file


    output:
    path "genome_index",  emit: index_dir


    // why is reads instead of read 1 and read 2

  script:
    """
    mkdir -p genome_index
    STAR \
        --runThreadN ${task.cpus} \
        --runMode genomeGenerate \
        --genomeDir genome_index \
        --genomeFastaFiles ${genome_fasta} \
        --sjdbGTFfile ${gtf_file}
    """
}

