#!/usr/bin/env python3
"""Simulate one window of the reference population with stdpopsim/msprime."""
import argparse

import stdpopsim


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--chrom", required=True)               # 1..22, no 'chr'
    p.add_argument("--start", type=int, required=True)
    p.add_argument("--end", type=int, required=True)
    p.add_argument("--n-samples", type=int, required=True)  # diploid individuals
    p.add_argument("--seed", type=int, required=True)       # run-level seed
    p.add_argument("--out", required=True)
    a = p.parse_args()

    species = stdpopsim.get_species("HomSap")
    model = species.get_demographic_model("OutOfAfrica_2T12")
    # Tennessen's model carries its own mutation rate, which stdpopsim does not
    # apply to the contig unless it is passed explicitly.
    contig = species.get_contig(
        f"chr{a.chrom}",
        genetic_map="HapMapII_GRCh38",
        mutation_rate=model.mutation_rate,
        left=a.start,
        right=a.end,
    )

    # One reproducible seed per window; the offset is unique within a run.
    window_seed = (a.seed * 1_000_003 + int(a.chrom) * 1_000 + a.start // 1_000_000) % (2**32 - 2) + 1

    ts = stdpopsim.get_engine("msprime").simulate(
        model, contig, {"EUR": a.n_samples}, seed=window_seed
    )

    # stdpopsim >= 0.3 keeps real chromosome coordinates: sites lie inside
    # [start, end) and sequence_length is the whole chromosome.
    positions = ts.tables.sites.position
    assert ts.num_sites > 0, "no segregating sites simulated"
    assert positions.min() >= a.start and positions.max() < a.end, "sites outside the requested window"

    ts.dump(a.out)


if __name__ == "__main__":
    main()