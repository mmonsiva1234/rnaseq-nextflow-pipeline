#!/usr/bin/env nextflow

process EXTRACTGENE {
    label 'process_low'
    container 'ghcr.io/bf528/pandas:latest'
    publishDir params.outdir

    input:
    path gtf

    output:
    path ("gene_id_to_name.txt"), emit: id2name

    shell:
    """
     gtf_extract_ids.py -i $gtf -o gene_id_to_name.txt
    """
}
