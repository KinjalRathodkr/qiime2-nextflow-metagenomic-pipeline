
/* PROCESS 1 : DENOISING_DADA2
 * Purpose: to generate OTU from the demux-paired-end.qza file
 */

process DENOISING_DADA2 {

    // publishDir
    publishDir "${params.outdir}/${params.denoising_dir_dada2}", mode: 'copy'

    // input path
    input:
    path demux_qza

    // output path
    output:
    path "reps-seq-dada2.qza", emit: reps_seq_dada2_qza
    path "feature-table-dada2.qza", emit: feature_table_dada2_qza
    path "stats-dada2.qza", emit: stats_dada2_qza

    // script
    script:
    """
    echo "Denoising using DADA2 for demux-paired-end.qza file"
    qiime dada2 denoise-paired \\
        --i-demultiplexed-seqs ${demux_qza} \\
        --p-trim-left-f ${params.trim_left_f} \\   // trim the non-biological sequences (primers or adapter) from 5 prime end in forward reads
        --p-trim-left-r ${params.trim_left_r} \\  // trim the non-biological sequences (primers or adapter) from 5 prime end in reverse reads
        --p-trunc-len-f ${params.trunc_len_f} \\  // trunc the quality of base from 3 prime end in forward reads
        --p-trunc-len-r ${params.trunc_len_r} \\  // trunc the quality of base from 3 prime end in reverse reads 
        --p-n-threads ${params.threads} \\
        --o-representative-sequences reps-seq-dada2.qza \\
        --o-table feature-table-dada2.qza \\
        --o-denoising-stats stats-dada2.qza
        
    if [ \$? -ne 0 ]; then
        echo "Error: DADA2 denoising failed. Check input data or file path."
        exit 1
    fi    

    echo "File will be saved to: ${params.outdir}/${params.denoising_dir_dada2}"
    """

}

/* PROCESS 2 : DENOISING DATA VISUALIZATION
 * Purpose: To convert all .qza file to .qzv file for visualization.
 */

 process DENOISING_VISUALIZATION_DADA2 {

    // publishDir 
    publishDir "${params.outdir}/${params.denoising_dir_dada2}", mode: 'copy'

    // input file path 
    input:
    path reps_seq_dada2_qza
    path feature_table_dada2_qza
    path stats_dada2_qza
    path metadata_file

    // output file path 
    output:
    path "reps-seq-dada2.qzv", emit: reps_seq_dada2_qzv
    path "feature-table-dada2.qzv", emit: feature_table_dada2_qzv
    path "stats-dada2.qzv", emit: stats_dada2_qzv

    // Script 
    script:
    """
    echo "Converting stats-dada2.qza to stats-dada2.qzv"
    qiime metadata tabulate \\
    --m-input-file ${stats_dada2_qza} \\
    --o-visualization stats-dada2.qzv

    echo "Converting feature-table-dada2.qza to feature-table-dada2.qzv"
    qiime feature-table summarize \\
        --i-table ${feature_table_dada2_qza} \\
        --m-sample-metadata-file ${metadata_file} \\
        --o-visualization feature-table-dada2.qzv

    echo "Converting reps-seq-dada2.qza to reps-seq-dada2.qzv file."
    qiime feature-table tabulate-seqs \\
        --i-data ${reps_seq_dada2_qza} \\
        --o-visualization reps-seq-dada2.qzv

    if [ \$? -ne 0 ]; then 
        echo "Error: DADA2 data converting failed. Check the file path."
        exit 1
    fi

    echo "File will be saved to: ${params.outdir}/${params.denoising_dir_dada2}"

    """
 }