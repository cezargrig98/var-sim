workflow COALESCENT_SIM {
    main:
    def valid = ['design1', 'design1_2', 'design2', 'design5']
    if ( !(params.design in valid)) {
        error "Unknown --design '${params.design}'. Choose one of: ${valid.join(', ')}"
    }

    log.info "design = ${params.design} seed = ${params.seed} windows = ${params.n_windows} samples = ${params.n_samples}"
}