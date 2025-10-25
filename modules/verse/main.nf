#!/usr/bin/env nextflow

process VERSE {
    label 'process_medium'
    container 'ghcr.io/bf528/verse:latest'
    publishDir "${params.results}/verse", mode:'copy'

    input:
    tuple val(sample_id), path(bam)
    path gtf

    output:
    // path "${sample_id}.exon.txt.exon.txt", emit: counts
    path "${sample_id}.exon.txt", emit: counts
    path "${sample_id}.exon.summary.txt", optional: true, emit: summary

    script:
    """
    verse -a ${gtf} \
          -t exon \
          -S \
          -P \
          -o ${sample_id} \
          ${bam}

    """
}


