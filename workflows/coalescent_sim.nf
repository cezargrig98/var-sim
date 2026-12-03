include { EXTRACT_CDS } from '../modules/local/extract_cds'
include { SELECT_WINDOWS } from '../modules/local/select_windows'
workflow COALESCENT_SIM {
    main:
    def valid = ['design1', 'design1_2', 'design2', 'design5']
    if ( !(params.design in valid)) {
        error "Unknown --design '${params.design}'. Choose one of: ${valid.join(', ')}"
    }

    def gtf = channel.fromPath(params.gencode_gtf)
    EXTRACT_CDS(gtf)
    
    //extracting bed with reference windows
    def chrom_sizes = channel.fromPath(params.chrom_sizes, checkIfExists: true)
    SELECT_WINDOWS(EXTRACT_CDS.out.bed, chrom_sizes, params.n_windows, params.window_size)

    log.info "design = ${params.design} seed = ${params.seed} windows = ${params.n_windows} samples = ${params.n_samples}"
}