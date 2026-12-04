include { DOWNLOAD_GENETIC_MAP } from '../modules/local/download_genetic_map'
include { SIMULATE_WINDOW      } from '../modules/local/simulate_window'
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

    //working on the windows
    DOWNLOAD_GENETIC_MAP()

    def windows = SELECT_WINDOWS.out.windows
        .splitCsv(header: true, sep: '\t')
        .map { row -> tuple([id: "chr${row.chrom}_${row.start}"], row.chrom, row.start, row.end) }

    SIMULATE_WINDOW(windows, DOWNLOAD_GENETIC_MAP.out.cache, params.n_samples, params.seed)

    log.info "design = ${params.design} seed = ${params.seed} windows = ${params.n_windows} samples = ${params.n_samples}"
}