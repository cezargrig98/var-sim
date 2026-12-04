process DOWNLOAD_GENETIC_MAP {
    label 'process_single'

    conda "${projectDir}/envs/sim.yml"

    output:
    path 'stdpopsim_cache', emit: cache
    tuple val("${task.process}"), val('stdpopsim'), eval("python -c 'import stdpopsim; print(stdpopsim.__version__)'"), topic: versions

    script:
    """
    mkdir stdpopsim_cache
    export STDPOPSIM_CACHE=\$PWD/stdpopsim_cache
    python -c "import stdpopsim; stdpopsim.get_species('HomSap').get_genetic_map('HapMapII_GRCh38').download()"
    """

    stub:
    """
    mkdir stdpopsim_cache
    """
}