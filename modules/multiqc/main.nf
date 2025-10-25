#!/usr/bin/env nextflow
process MULTIQC {
    label 'process_medium'
    container 'ghcr.io/bf528/multiqc:latest'
    publishDir params.results, mode: 'copy'

    input:
    path multiqc_files

    output:
    path "multiqc_report.html", emit: html

    script:
    """
    multiqc -f . 
    """
}