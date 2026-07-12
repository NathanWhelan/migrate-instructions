#!/usr/bin/env bash

##Will same a populations.sample.fa file from populations output and select a subset of random loci. Must
##modify the code below to change input file name, ouput file name, number of loci, and seed for random selection

set -euo pipefail

#Extract distinct locus IDs (only if not already present)
  grep '^>' populations.samples.fa \
    | sed -E 's/^>CLocus_([0-9]+)_.*/\1/' \
    | sort -n -u > locus_ids.txt

#Randomly select number locus IDs (reproducible seed via `yes 42`). -n equalf number
shuf -n 100 --random-source=<(yes 42) locus_ids.txt | sort -n > selected_loci.txt

#Extract the header comment plus every FASTA record belonging to those loci
awk -v locfile="selected_loci.txt" '
BEGIN{
  while ((getline l < locfile) > 0) want[l]=1
}
/^#/{ print; next }
/^>/{
  match($0, /^>CLocus_([0-9]+)_/, m)
  keep = (m[1] in want)
  if (keep) print
  next
}
{
  if (keep) print
}
' populations.samples.fa > populations.samples.subset100.fa
