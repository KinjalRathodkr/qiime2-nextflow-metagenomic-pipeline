/* Process 1: FUNCTION_ANALYSIS
 * Purpose: To identify functional annotation within the microbial coummunity
 */

process FUNCTION_ANALYSIS {
    // publishDir
    publishDir "${params.outdir}/${params.fun_ana}", mode: 'copy'

    // input path 
    input:
    path denoising_reps_seq_qza
    path denoising_feature_table_qza

    // output path 
    output:
    path "ko-metagenome.qza", emit: ko_metagenome_qza
    path "ec-metagenome.qza", emit: ec_metagenome_qza
    path "pathway-abundance.qza", emit: pathway_abundance_qza

    // script
    script:
    """
    echo "Functional_Analysis"
    
    qiime picrust2 full-pipeline \\
        --i-seq ${denoising_reps_seq_qza} \\
        --i-table ${denoising_feature_table_qza} \\
        --o-ko-metagenome ko-metagenome.qza \\
        --o-ec-metagenome ec-metagenome.qza \\
        --o-pathway-abundance pathway-abundance.qza 

    if [ \$? -ne 0 ]; then
        echo "Error: Function analysis failed. Check the file path."
        exit 1
    fi 

    echo "File will be saved to: ${params.outdir}/${params.fun_ana}"

    """
}

process FUNCTION_VISUALIZATION {

    // publishDir
    publishDir "${params.outdir}/${params.fun_ana}", mode: 'copy'

    // input path
    input:
    path ko_metagenome_qza
    path ec_metagenome_qza
    path pathway_abundance_qza

    // output path
    output:
    path "ko-metagenome.qzv", emit: ko_metagenome_qzv
    path "ec-metagenome.qzv", emit: ec_metagenome_qzv
    path "pathway-abundance.qzv", emit: pathway_abundance_qzv

    // script
    script:
    """
    echo "Visualizing the .qza file to .qzv file."
    
    qiime feature-table summarize \\
        --i-table ${ko_metagenome_qza} \\
        --o-visualization ko-metagenome.qzv

    qiime feature-table summarize \\
        --i-table ${ec_metagenome_qza} \\
        --o-visualization ec-metagenome.qzv
    
    qiime feature-table summarize \\
        --i-table ${pathway_abundance_qza} \\
        --o-visualization pathway-abundance.qzv

    if [ \$? -ne 0 ]; then
        echo "Error: Visualizing failed. Check the file path."
        exit 1
    fi

    echo "File will be saved to:${params.outdir}/${params.fun_ana}"

    """
}