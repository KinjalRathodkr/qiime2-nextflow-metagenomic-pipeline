 /* PROCESS 1 : DENOISING USING DEBLUR
  * Purpose: to generate OTU from the demux-paired-end-filtered file
  */

process DENOISING_DEBLUR {

    // publishDir 
    publishDir "${params.outdir}/${params.denoising_dir}", mode: 'copy'

    // Input file path 
    input:
    path demux_qza

    // Output file path 
    output:
    path "reps-seq-deblur.qza", emit: reps_seq_qza
    path "feature-table-deblur.qza", emit: feature_table_qza
    path "stats-deblur.qza", emit: stats_deblur_qza
    
    // Script section
    script:
    """
    echo "Denoising using Deblur for demux_filtered.qza file."

    qiime deblur denoise-16S \\
        --i-demultiplexed-seqs ${demux_qza} \\
        --p-trim-length ${params.trim_length} \\
        --o-representative-sequences reps-seq-deblur.qza \\
        --o-table feature-table-deblur.qza \\
        --o-stats stats-deblur.qza 

    if [ \$? -ne 0 ]; then 
        echo "Error: Deblur denoising failed. Check input data or file path."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.denoising_dir}" 
    """
}

/* PROCESS 2 : DENOISING DATA VISUALIZATION
 * Purpose: To convert all .qza file to .qzv file for visualization.
 */

 process DENOISING_VISUALIZATION_DEBLUR {

    // publishDir 
    publishDir "${params.outdir}/${params.denoising_dir}", mode: 'copy'

    // input file path 
    input:
    path reps_seq_qza
    path feature_table_qza
    path stats_deblur_qza
    path metadata_file

    // output file path 
    output:
    path "reps-seq-deblur.qzv", emit: reps_seq_qzv
    path "feature-table-deblur.qzv", emit: feature_table_qzv
    path "stats-deblur.qzv", emit: stats_qzv

    // Script 
    script:
    """
    echo "Converting stats-deblur.qza to stats-deblur.qzv"
    qiime deblur visualize-stats \\
        --i-deblur-stats ${stats_deblur_qza} \\
        --o-visualization stats-deblur.qzv

    echo "Converting feature-table-deblur.qza to feature-table-deblur.qzv"
    qiime feature-table summarize \\
        --i-table ${feature_table_qza} \\
        --m-sample-metadata-file ${metadata_file} \\
        --o-visualization feature-table-deblur.qzv

    echo "Converting reps-seq-deblur.qza to reps-seq-deblur.qzv file."
    qiime feature-table tabulate-seqs \\
        --i-data ${reps_seq_qza} \\
        --o-visualization reps-seq-deblur.qzv

    if [ \$? -ne 0 ]; then 
        echo "Error: Deblur data converting failed. Check the file path."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.denoising_dir}"

    """
 }