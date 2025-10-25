#!/usr/bin/env nextflow

process MERGE_COUNTS {
    label 'process_low'
    container 'ghcr.io/bf528/pandas:latest'
    publishDir "${params.results}/counts", mode: 'copy'

    input:
    val exon_files

    output:
    path 'merged_counts.csv', emit: merged_counts

    script:
    """
    python /projectnb/bf528/students/monsivam/project-2-monsivam/bin/merge_counts.py \
        -i ${exon_files.join(' ')} \
        -o merged_counts.csv
        echo "Files staged in workdir:"
        ls -lh
    """
}