process SIMULATE_WINDOW {
    tag "${meta.id}"
    label 'process_medium'

    conda "${projectDir}/envs/sim.yml"

    input:
    tuple val(meta), val(chrom), val(start), val(end)
    path cache
    val n_samples
    val seed

    output:
    tuple val(meta), val(chrom), val(start), val(end), path("${meta.id}.trees"), emit: trees
    tuple val("${task.process}"), val('stdpopsim'), eval("python -c 'import stdpopsim; print(stdpopsim.__version__)'"), topic: versions

    script:
    """
    export STDPOPSIM_CACHE=\$PWD/${cache}
    simulate_window.py \\
        --chrom ${chrom} --start ${start} --end ${end} \\
        --n-samples ${n_samples} --seed ${seed} \\
        --out ${meta.id}.trees
    """

    stub:
    """
    touch ${meta.id}.trees
    """
}