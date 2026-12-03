process SELECT_WINDOWS {
    label 'process_single'

    conda "${projectDir}/envs/intervals.yml"

    input:
    path cds_bed
    path chrom_sizes
    val n_windows
    val window_size

    output:
    path 'windows.tsv', emit: windows
    tuple val("${task.process}"), val('bedtools'), eval("bedtools --version | sed 's/bedtools v//'"), topic: versions

    script:
    """
    bedtools makewindows -g ${chrom_sizes} -w ${window_size} \\
        | awk -v w=${window_size} '(\$3 - \$2) == w' \\
        | bedtools coverage -a - -b ${cds_bed} \\
        | sort -k5,5nr -k1,1n -k2,2n \\
        | awk -v n=${n_windows} 'NR <= n' \\
        | sort -k1,1n -k2,2n \\
        | awk 'BEGIN { OFS = "\\t"; print "chrom", "start", "end", "coding_bases", "coding_fraction" }
               { print \$1, \$2, \$3, \$5, \$7 }' > windows.tsv
    """

    stub:
    """
    touch windows.tsv
    """
}