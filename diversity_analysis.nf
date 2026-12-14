/* PROCESS 1: CREATION OF PHYLOGENETIC TREE
 * Purpose: to generate phylogentic tree for diversity analysis
 */

process PHYLOGENETIC_TREE {
    // publishDir
    publishDir "${params.outdir}/${params.phylo_dir}", mode:'copy'

    // input path
    input:
    path denoising_reps_seq_qza

    // output path
    output:
    path "aligned-reps-seq.qza", emit: aligned_reps_seq_qza
    path "masked-aligned-reps-seq.qza", emit: masked_aligned_reps_seq_qza
    path "rooted-tree.qza", emit: rooted_tree_qza
    path "unrooted-tree.qza", emit: unrooted_tree_qza

    // script 
    script:
    """
    echo "Generation of phylogentic tree."
    
    qiime phylogeny align-to-tree-mafft-fasttree \\
        --i-sequences ${denoising_reps_seq_qza} \\
        --o-alignment aligned-reps-seq.qza \\
        --o-masked-alignment masked-aligned-reps-seq.qza \\
        --o-tree unrooted-tree.qza \\
        --o-rooted-tree rooted-tree.qza

    if [ \$? -ne 0 ]; then
        echo "Error: Phylogenetic tree generation failed. Check the file path."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.phylo_dir}"

    """
}

/* Process 2: CORE METRICS GENERATION
 * Purpose: to create core metrics from rooted-tree for diversity analysis
 */

process CORE_METRICS {

    // publishDir
    publishDir "${params.outdir}/${params.phylo_dir}", mode: 'copy'

    // input path 
    input:
    path rooted_tree_qza
    path denoising_feature_table_qza
    path metadata_file
    
    // output path 
    output:
    path "core-metrics-results", emit: core_metrics_results
    path "core-metrics-results/faith_pd_vector.qza", emit: faith_pd_qza
    path "core-metrics-results/evenness_vector.qza", emit: evenness_qza

    // Script
    script:
    """
    echo "Creating core-metric(diversity results) from rooted-tree.qza"

    qiime diversity core-metrics-phylogenetic \\
        --i-phylogeny ${rooted_tree_qza} \\
        --i-table ${denoising_feature_table_qza} \\
        --p-sampling-depth ${params.sampling_depth} \\
        --m-metadata-file ${metadata_file} \\
        --output-dir core-metrics-results

    if [ \$? -ne 0 ]; then
        echo "Error: core-metric generation failed. Check the file path."
        exit 1
    fi

    echo "Calculating core-metrics for Alpha and Beta diversity from the rooted tree ran successfully."

    """
}

/* Process 3: RICHNESS VISULIZATION
 * Purpose: to visulize the alpha richness within the community from the core-metric using fath_pd_vector.
 */

process RICHNESS_VISUALIZATION {

    // pubblishDir
    publishDir "${params.outdir}/${params.phylo_dir}/core-metrics-results", mode: 'copy'

    // input path 
    input: 
    path faith_pd_qza
    path metadata_file

    // output path 
    output:
    path "faith-pd-group-significance-richness.qzv", emit: richness_qzv

    // script
    script:
    """
    echo "Visualizing Alpha Diversity"
    echo "Visualizing the richness within the microbial community using faith_pd_vector"
        
    qiime diversity alpha-group-significance \\
        --i-alpha-diversity ${faith_pd_qza} \\
        --m-metadata-file ${metadata_file} \\
        --o-visualization faith-pd-group-significance-richness.qzv
    if [ \$? -ne 0 ]; then
        echo "Error: Visualizing richness failed. Check the file path or metadata file."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.phylo_dir}/core-metrics-results"
    """
}

/* Process 4: EVENNESS_VISUALIZATION
 * Purpose: to visualize the evenness within the microbial community using evennes_vector"
 */

process EVENNESS_VISUALIZATION {

    // publishDir
    publishDir "${params.outdir}/${params.phylo_dir}/core-metrics-results", mode: 'copy'

    // input path 
    input:
    path evenness_qza
    path metadata_file

    // output path
    output:
    path "evenness-group-significance.qzv", emit: eveness_qzv

    // script
    script:
    """
    echo "Visualizing the evenness within the microbial community using evennes_vector"

    qiime diversity alpha-group-significance \\
        --i-alpha-diversity ${evenness_qza} \\
        --m-metadata-file ${metadata_file} \\
        --o-visualization evenness-group-significance.qzv

    if [ \$? -ne 0 ]; then 
        echo "Error: Visualizing eveness failed. Check the file path or metadata file."
        exit 1
    fi 

    echo "File will be saved to: ${params.outdir}/${params.phylo_dir}/core-metrics-results"
    """
}