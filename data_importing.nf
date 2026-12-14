/* Process 1 - QIIME2_IMPORT
 * Purpose: import fastq file into QIIME2 format(.qza)
 */
process QIIME2_IMPORT {
    /*
     * publishDir directive : this will automatically create a directory
     * mode: 'copy' means it will create actual file copies at the results/Demux_data location
     */
    publishDir "${params.outdir}/${params.demux_dir}", mode: 'copy'

    /* Input file
     * path for manifest_file
     */
    input:
    path manifest_file

    /* Output file
     * path for demux-paired-end.qza
     * emit: demux_qza (creates a named channel for downstream process)
     */
    output:
    path "demux-paired-end.qza", emit: demux_qza

    /* Script section
     * contain the actual command to execute
     */
    script:
    """
    echo "Importing data into QIIME2 format"

    qiime tools import \\
        --type 'SampleData[PairedEndSequencesWithQuality]' \\
        --input-path ${manifest_file} \\
        --output-path demux-paired-end.qza \\
        --input-format PairedEndFastqManifestPhred33V2

    if [ \$? -ne 0 ]; then 
        echo "Error: Qiime2 data import failed. Check the manifest file format."
        exit 1
    fi
    echo "File will be saved to: ${params.outdir}/${params.demux_dir}"
    """
}

/* Process 2 : QIIME2_DEMUX_SUMMARIZE
 * Purpose: create visualization(.qzv) from imported data(.qza)
 */

process QIIME2_DEMUX_SUMMARIZE {

    // publishDir- to create a directory
    publishDir "${params.outdir}/${params.demux_dir}", mode: 'copy'

    // Input file: path demux_qza 
    input:
    path demux_qza

    // Output file: demux-paired-end.qzv
    output:
    path "demux-paired-end.qzv", emit: demux_qzv

    // Script: create visualization file for demux data
    script:
    """
    echo "Converting .qza file to .qzv file"
    qiime demux summarize \\
        --i-data ${demux_qza} \\
        --o-visualization demux-paired-end.qzv

    if [ \$? -ne 0 ]; then 
        echo "Error: QIIME2 demux summarize failed. Check the input .qza file."
        exit 1
    fi
    echo "File will be saved to: ${params.outdir}/${params.demux_dir}"
    """
}