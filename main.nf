#!/usr/bin/env nextflow
params.results = params.outdir ?: "$projectDir/results/"

include { FASTQC } from './modules/fastqc'
include { EXTRACTGENE } from './modules/extractgene'
include { STAR_INDEX } from './modules/star_index'
include { STAR_ALIGN } from './modules/star_align'
include { MULTIQC } from './modules/multiqc'
include {VERSE} from './modules/verse'
include { MERGE_COUNTS} from './modules/merge_counts'

workflow {

    fastqc_ch = Channel.fromFilePairs(params.reads).transpose()
    align_ch =  Channel.fromFilePairs(params.reads)


    FASTQC(fastqc_ch)

    EXTRACTGENE(params.gtf)

     // Run STAR index to generate genomeDir for STAR_ALIGN
    STAR_INDEX(params.genome,params.gtf).index_dir.set{star_index_out}

    STAR_ALIGN(align_ch, star_index_out)
 
    
   // multiqc_ch = FASTQC.out.zip
     //   .map {sample_id, file -> file }
       // .mix(STAR_ALIGN.out.star_log.map {sample_id, file -> file})
        //.collect()
    multiqc_ch = FASTQC.out.zip
        .map { sample_id, file -> file }
        .mix(STAR_ALIGN.out.star_log)
        .collect()

    MULTIQC(multiqc_ch)

    // VERSE
    gtf_ch = Channel.value(file(params.gtf))
   // verse_input_ch = STAR_ALIGN.out.bam.map { bam -> tuple(bam.baseName.replace('.Aligned.out.bam',''), bam) }
    verse_input_ch = STAR_ALIGN.out.bam.map { bam -> tuple(bam.baseName.replace('.Aligned.sortedByCoord.out.bam',''), bam) }

    verse_out = VERSE(verse_input_ch, gtf_ch)

// The VERSE module usually emits two outputs: counts and summary
// Use the first output channel (the counts files)
    exon_files_ch = verse_out.counts

// Collect all exon count files into a list
    exon_files_list_ch = exon_files_ch.collect()

// Merge all counts
    MERGE_COUNTS(exon_files_list_ch)
}