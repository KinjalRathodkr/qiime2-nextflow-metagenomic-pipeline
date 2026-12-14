include { QIIME2_IMPORT; QIIME2_DEMUX_SUMMARIZE } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/data_importing'
include { DENOISING_DADA2; DENOISING_VISUALIZATION_DADA2 } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/denoising_dada2'
include { DENOISING_DEBLUR; DENOISING_VISUALIZATION_DEBLUR } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/denoising_deblur'
include { TAXONOMIC_CLASSIFICATION; TAXONOMIC_BARPLOT } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/taxonomic_classification'
include { PHYLOGENETIC_TREE; CORE_METRICS; RICHNESS_VISUALIZATION; EVENNESS_VISUALIZATION } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/diversity_analysis'
include { FUNCTION_ANALYSIS; FUNCTION_VISUALIZATION } from '/mnt/d/Kinjal/Metagenomic_pipeline/Final_pipeline/module/functional_analysis'

workflow METAGENOMIC_PIPELINE {
    take:
    manifest_ch
    metadata_ch
    classifier_ch
    classifier_type_ch

    main:
    // Step 1: Data importing
    QIIME2_IMPORT(manifest_ch)
    QIIME2_DEMUX_SUMMARIZE(QIIME2_IMPORT.out.demux_qza)

    // Step 2: Denoising (choose between DADA2 and DEBLUR)
    if (params.use_deblur) {
        DENOISING_DEBLUR(QIIME2_IMPORT.out.demux_qza)
        DENOISING_VISUALIZATION_DEBLUR(
            DENOISING_DEBLUR.out.reps_seq_qza,
            DENOISING_DEBLUR.out.feature_table_qza,
            DENOISING_DEBLUR.out.stats_deblur_qza,
            metadata_ch
        )
        reps_seq_ch = DENOISING_DEBLUR.out.reps_seq_qza
        feature_table_ch = DENOISING_DEBLUR.out.feature_table_qza
    } else {
        DENOISING_DADA2(QIIME2_IMPORT.out.demux_qza)
        DENOISING_VISUALIZATION_DADA2(
            DENOISING_DADA2.out.reps_seq_dada2_qza,
            DENOISING_DADA2.out.feature_table_dada2_qza,
            DENOISING_DADA2.out.stats_dada2_qza,
            metadata_ch
        )
        reps_seq_ch = DENOISING_DADA2.out.reps_seq_dada2_qza
        feature_table_ch = DENOISING_DADA2.out.feature_table_dada2_qza
    }

    // Step 3: Taxonomic classification 
    TAXONOMIC_CLASSIFICATION(classifier_ch, reps_seq_ch, classifier_type_ch)
    TAXONOMIC_BARPLOT(
        TAXONOMIC_CLASSIFICATION.out.taxonomy_qza,
        feature_table_ch,
        metadata_ch,
        classifier_type_ch
    )

    // Step 4: Diversity Analysis
    PHYLOGENETIC_TREE(reps_seq_ch)
    CORE_METRICS(PHYLOGENETIC_TREE.out.rooted_tree_qza, feature_table_ch, metadata_ch)
    RICHNESS_VISUALIZATION(CORE_METRICS.out.faith_pd_qza, metadata_ch)
    EVENNESS_VISUALIZATION(CORE_METRICS.out.evenness_qza, metadata_ch)

    // Step 5: Functional Analysis
    FUNCTION_ANALYSIS(reps_seq_ch, feature_table_ch)
    FUNCTION_VISUALIZATION(
        FUNCTION_ANALYSIS.out.ko_metagenome_qza,
        FUNCTION_ANALYSIS.out.ec_metagenome_qza,
        FUNCTION_ANALYSIS.out.pathway_abundance_qza
    )

    emit:
    demux_qza = QIIME2_IMPORT.out.demux_qza
    demux_qzv = QIIME2_DEMUX_SUMMARIZE.out.demux_qzv
    reps_seq = reps_seq_ch
    feature_table = feature_table_ch
    taxonomy = TAXONOMIC_CLASSIFICATION.out.taxonomy_qza
    taxonomy_barplot = TAXONOMIC_BARPLOT.out.taxonomy_qzv
    core_mmetrics = CORE_METRICS.out.core_metrics_results
    functional_results = FUNCTION_ANALYSIS.out
}




















