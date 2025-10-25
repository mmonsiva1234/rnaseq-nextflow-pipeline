#!/usr/bin/env nextflow
process FASTQC {
    label 'process_low'
    container 'ghcr.io/bf528/fastqc:latest'
    publishDir params.outdir, mode:'copy'
    cache false

    input:
    tuple val(sample_id), path(read_file)

    output:
    tuple val(sample_id), path('*.zip'), emit: zip
    tuple val(sample_id), path('*.html'), emit: html

    // why is reads instead of read 1 and read 2

    script:
    """ 
    fastqc -t $task.cpus $read_file
    """
}


