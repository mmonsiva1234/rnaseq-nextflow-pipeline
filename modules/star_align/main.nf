#!/usr/bin/env nextflow
process STAR_ALIGN {
    label 'process_high'
    container 'ghcr.io/bf528/star:latest'
    publishDir "${params.results}/star_align", mode:'copy'

    input:
    tuple val(sample_id), path(reads)
    path genome_dir

    output:
    path "${sample_id}.Aligned.sortedByCoord.out.bam", emit: bam
    path "${sample_id}.Log.final.out", emit: star_log

    script:
    """
     STAR \
        --runThreadN ${task.cpus} \
        --genomeDir ${genome_dir} \
        --readFilesIn ${reads.join(' ')} \
        --readFilesCommand zcat \
        --outFileNamePrefix ${sample_id}. \
        --outSAMtype BAM SortedByCoordinate \
        2> ${sample_id}.Log.final.out
    """
}