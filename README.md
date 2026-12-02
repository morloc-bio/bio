# bio

Format-free bioinformatics types for morloc: sequences, coordinate mappings, gene and transcript models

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
module tools (locate, pieces, genesOf)

import root
import bio/bio
import bio/bio-rust

-- A transcript on genome sequence 0, from its exons in transcript order
model :: [(U64, U64, Orient)] -> Mapping Transcript Genome
model exons = tiled 0 0 exons

--' Genome position of a transcript position, and whether the strands agree
locate :: [(U64, U64, Orient)] -> Int -> ?(Int, Bool)
locate exons x = projectPoint (model exons) x

--' Where a stretch of a transcript lies on the genome
pieces :: [(U64, U64, Orient)] -> U64 -> U64 -> [Piece Genome]
pieces exons s e = project (model exons) {seqid = 0, segment = {start = s, end = e, strand = Plus}}

--' The gene of each mapper reference, -1 for none
genesOf :: [Str] -> [GeneInfo] -> [Int]
genesOf refs genes = refGenes refs genes
EOF
morloc make -o tools tools.loc
```

Find position 12 of a minus-strand transcript on the genome:

```sh
./tools locate '[[200,20,"Rev"],[100,10,"Rev"]]' 12
[207,false]
```

Carry a stretch of a transcript across an exon junction:

```sh
./tools pieces '[[100,10,"Fwd"],[200,5,"Fwd"]]' 8 14
[{"Mapped":[{"seqid":0,"segment":{"start":108,"end":110,"strand":"Plus"}}]},{"Mapped":[{"seqid":0,"segment":{"start":200,"end":204,"strand":"Plus"}}]}]
```

Find the gene of each mapper reference:

```sh
./tools genesOf '["t3","decoy","t1"]' '[{"id":"g1","name":"One","biotype":"","txs":["t1","t2"]},{"id":"g2","name":"g2","biotype":"","txs":["t3"]}]'
[1,-1,0]
```
