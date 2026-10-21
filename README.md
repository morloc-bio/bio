# bio

Bioinformatics data types and functional signatures for morloc

## Installation

Install Morloc, build an environment if you do not have one, then enter a
shell in it and install this module and its Rust implementation:

```sh
curl -fsSL https://morloc.io/install.sh | sh
mim new      # build the environment
mim shell    # enter the environment
morloc install morloc-bio/bio
morloc install morloc-bio/bio-rust
```

Details on Morloc and its installation are in the
[documentation](https://morloc-project.github.io/docs/).

## Examples

Import bio with an implementation (`bio-rust` or `bio-cpp`) and build a tool from it:

```sh
cat > tools.loc << 'EOF'
module tools (names, toFasta, splice, locate)

import root
import bio
import bio-rust

--' Names of the sequences in a FASTA file
names :: Str -> <IO> [Str]
names = fastaNames

--' Convert FASTQ to FASTA
toFasta :: Str -> Str -> <IO> ()
toFasta fq fa = writeFasta fa (mapSource (map fastqToFasta) (readFastq fq))

--' Write the spliced transcripts of an annotation as FASTA
splice :: Str -> Str -> Str -> <IO> [Str]
splice genome gtf out = do
  es <- collectSource (readGtfEntries gtf)
  writeTranscriptFasta genome es out

--' Genome position of a position on each transcript
locate :: Str -> Str -> Int -> <IO> [(Str, ?(Int, Bool))]
locate genome gtf pos = do
  seqs <- fastaNames genome
  es <- collectSource (readGtfEntries gtf)
  map (\m -> (.id m, projectPoint (.mapping m) pos)) (transcriptModels seqs es)
EOF
morloc make -o tools tools.loc

printf '>chr1 test genome\nACGTACGTACGGGGCCCCAATTTTAAAACC\n' > genome.fa
printf '@r1\nACGT\n+\nIIII\n@r2\nGGCC\n+\nIIII\n' > reads.fq
printf 'chr1\t.\texon\t%s\t%s\t.\t%s\t.\tgene_id "%s"; transcript_id "%s";\n' \
  3 6 + g1 t1  11 14 + g1 t1  20 27 - g2 t2 > genes.gtf
```

List the sequences of a FASTA file:

```sh
./tools names genome.fa
["chr1"]
```

Convert FASTQ to FASTA:

```sh
./tools toFasta reads.fq reads.fa && cat reads.fa
>r1
ACGT
>r2
GGCC
```

Splice transcripts out of a genome, reverse complementing the minus strand:

```sh
./tools splice genome.fa genes.gtf tx.fa && cat tx.fa
["t1","t2"]
>t1
GTACGGGG
>t2
TTTAAAAT
```

Map position 5 of each transcript to its 0-based genome position and strand:

```sh
./tools locate genome.fa genes.gtf 5
[["t1",[11,true]],["t2",[21,false]]]
```
