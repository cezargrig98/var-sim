process EXTRACT_CDS {
    tag "${gtf.simpleName}"
    label 'process_single'

    conda "${projectDir}/envs/intervals.yml"

    input:
    path gtf

    output:
    path 'cds_merged.bed', emit: bed
    tuple val("${task.process}"), val('bedtools'), eval("bedtools --version | sed 's/bedtools v//'"), topic: versions

    script:
    """
    gzip -dc ${gtf} \\
        | awk -F'\\t' 'BEGIN { OFS = "\\t" }
            \$3 == "CDS" && \$1 ~ /^chr([1-9]|1[0-9]|2[0-2])\$/ {
                chrom = \$1; sub(/^chr/, "", chrom)
                print chrom, \$4 - 1, \$5
            }' \\
        | sort -k1,1 -k2,2n \\
        | bedtools merge -i - > cds_merged.bed
    """

    stub:
    """
    touch cds_merged.bed
    """
}