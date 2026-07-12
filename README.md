# Migrate Instructions

**Author:** Nathan Whelan
**Date:** 2026-07-12

## Migrate Steps

MIGRATE is a challenging program to get running and to run correctly. It's rather easy to run it poorly (e.g., a misspecified geofile). There are not many points where the program will error or warning check poorly formatted files (e.g, it will just rescale distances oddly if a geofile is not in the right format).

However, MIGRATE is a powerful and useful program for examining movement patterns across collection sites. Based on my experience, MIGRATE is by far the best program for understanding historical movement/migration patterns for population genetics research. The results are useful for understanding contemporary movement and historical movement (e.g., before dams or other barriers were constructed).

## Prerequisites

These instructions assume that various scripts and programs are in the PATH.

1. IQ-TREE (https://github.com/iqtree/iqtree3)
2. select_random_loci.sh
3. Convert_Stacks_Fasta_to_Loci.py (https://github.com/NathanWhelan/Stacks_pipeline/tree/master/stacks-pipeline-scripts)
4. FASconCAT-G.pl (https://github.com/PatrickKueck/FASconCAT-G)
5. fasta2genotype2.py (https://github.com/NathanWhelan/fasta2genotype)

Note that file names may need to be changed if you are not using default outputs from STACKS.

## STACKS populations output

You will want the fasta-sample output from populations (`--fasta-samples`). Default output is `populations.samples.fa`

## Subsample Loci

First, subsample loci to a manageable number. In the past, I've done 100-200 depending on the size of the dataset.

The number of sites appears to be the biggest driver of computational time, so the more sites, the fewer loci (down to 100).

To subsample loci, use `select_random_loci.sh`. Modify the code inside the file for the number of loci and output file format. Modify the code if your input file has a name other than `populations.samples.fa`

```bash
select_random_loci.sh
```

## Model and parameter testing

Use `Convert_Stacks_Fasta_to_Loci.py`. Go into the output file and concatenate individual gene alignments. Then, run IQ-TREE.

```bash
mkdir ind-seqs
Convert_Stacks_Fasta_to_Loci.py -f populations.samples.subset200.fa -o ind-seqs/ -a consensus
cd ind-seq
FASconCAT-G.pl -p -p -l -s
iqtree3 -s FcC_supermatrix.phy -m MFP -mrate +G
```

## Migrate Parameters

At the end of the iqtree log file, there will be parameters for the best fit model (which has always been HKY+G on any dataset I examined for RADseq). You will need to specify the rates in Migrate. The easiest way to do that is to run migrate and create a paramfile where you specify the model in the menus and multiple rates where you tell migrate the alpha shape, which is also output by IQ-TREE.

## Convert to MIGRATE infile

First, you'll need to make small conversions to the `samples.subset#.fa` file.

Then, you'll use a script to convert to migrate format. Note that this script is interactive and requires input after the command is entered.

Edit the `fasta2genotype2.py` command based on the name of your popmap and what you want your output file to be named. The script will put `.outfile` at the end of the name you specify.

### Migrate Conversion Popmap

The popmap for the conversion script has a unique format. It's important to pay attention to sampleID or you will have individuals misassigned to populations. In short, the sampleID will follow how STACKS reads in files, which is based on bash sorting order. SampleID order **WILL NOT** be in the same order as the popmap, unless it also follows the bash sorting order.

#### Example Conversion popmap

NOTE: Headers are required.

| SampleID | IndividualID | PopulationID |
|----------|--------------|--------------|
| 1        | LampV_1      | PaintRock    |
| 2        | LampV_2      | PaintRock    |
| 3        | LampV_3      | PaintRock    |
| 4        | LampV_4      | PaintRock    |
| 5        | LampV_5      | PaintRock    |
| 6        | LampV_1      | PaintRock    |
| 7        | LampV_2      | PaintRock    |
| 8        | LampV_3      | PaintRock    |
| 9        | LampV_4      | PaintRock    |
| 10       | LampV_6      | PaintRock    |
| 11       | LampV_7      | PaintRock    |
| 12       | LampV105     | PaintRock    |
| 13       | LampV106     | PaintRock    |
| 14       | LampV107     | PaintRock    |
| 15       | LampV108     | PaintRock    |
| 16       | LampV110     | Emory        |
| 17       | LampV111     | Emory        |
| 18       | LampV112     | Emory        |
| 19       | LampV113     | Emory        |
| 20       | LampV114     | Emory        |
| 21       | LampV115     | Emory        |
| 22       | LampV116     | Emory        |
| 23       | LampV117     | Emory        |
| 24       | LampV118     | Emory        |
| 25       | LampV119     | Emory        |

### Code to convert

```bash
sed -i 's/\#.*//' populations.samples.subset200.fas
sed -i 's/ .*//' populations.samples.subset200.fas
fasta2genotype2.py populations.samples.subset200.fa NA popmap_migrate.txt NA infile.migrate
```

## Migrate GeoFile format

This is probably the trickiest format file for migrate.

Migrate uses a Phylip-like format. Here is an example format, but note that column separators are white space. You'll see that site names follow a strict phylip format (i.e., exact number of characters, including white space). Number of digits with decimal point must be the same for each row and column. So, if distances are 2.3, 4.8, 9.9, etc. among sites, the diagonal must be 0.0.

```
4
Buxahatch  0.0000 170.41 138.18 80.140
Ohatchee   170.41 0.0000 77.680 90.250
Choccoloc  138.18 77.680 0.0000 57.790
Coosa      80.140 90.250 57.790 0.0000
```

## Run Migrate

At this point, you should be able to run migrate. Be sure to modify the migration model as required for the models that you want to examine. Migrate parameter files should also be changed for output file names, geofiles, etc.
