/* PROCESS 1: TAXONOMIC_CLASSIFICATION
 * Purpose: to identify taxonomic classfication from denoising data(OTU i.e reps-seq-dada2/deblur.qza)
 */

process TAXONOMIC_CLASSIFICATION {

    // publishDir
    publishDir "${params.outdir}/${params.taxonomy_dir}", mode: 'copy'

    // input path
    input: 
    path classifier
    path denoising_reps_seq_qza 
    val classifier_type
    // output path
    output:
    path "taxonomy_${classifier_type}.qza", emit: taxonomy_qza

    // script
    script:
    """
    echo "Taxonomy Classification using Greengene Classifier"

    qiime feature-classifier classify-sklearn \\
        --i-classifier ${classifier} \\
        --i-reads ${denoising_reps_seq_qza} \\
        --o-classification taxonomy_${classifier_type}.qza

    if [ \$? -ne 0 ]; then 
        echo "Error: Classification failed. Check the file path or classifier."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.taxonomy_dir}"
    """
}

/* Process 2: TAXONOMIC BARPLOT 
 * Purpose: to generate taxonomic barplot from the taxonomy.qza file for classification visualization
 */

process TAXONOMIC_BARPLOT {

    // publishDir
    publishDir "${params.outdir}/${params.taxonomy_dir}", mode: 'copy'

    // input path 
    input:
    path taxonomy_qza
    path denoising_feature_table_qza
    path metadata_file
    val classifier_type

    // output
    output:
    path "taxonomy_barplot_${classifier_type}.qzv", emit: taxonomy_qzv

    // script
    script:
    """
    echo "Converting taxonomy.qza file to taxonomy_barplot.qzv file for visualization."

    qiime taxa barplot \\
        --i-table ${denoising_feature_table_qza} \\
        --i-taxonomy ${taxonomy_qza} \\
        --m-metadata-file ${metadata_file} \\
        --o-visualization taxonomy_barplot_${classifier_type}.qzv

    if [ \$? -ne 0 ]; then
        echo "Error: Building taxonomy barplot failed. Check the file path and metadata file."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.taxonomy_dir}"
    
    """

}