# bio is a specification; its tests run against each implementation.
#
#   make test    the shared suite against bio-cpp and bio-rust
#   make bench   readers and writers of both, see bench/run.sh

.PHONY: test bench clean

test:
	$(MAKE) -C ../bio-cpp
	$(MAKE) -C ../bio-rust

bench:
	bash bench/run.sh

clean:
	rm -rf bench/work bench/biobench-* bench/*-build
