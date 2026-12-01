# bio is a specification; its tests run against each implementation.
#
#   make test    the shared suite against bio-cpp and bio-rust

.PHONY: test clean

test:
	$(MAKE) -C ../bio-cpp
	$(MAKE) -C ../bio-rust

clean:
	$(MAKE) -C ../bio-cpp clean
	$(MAKE) -C ../bio-rust clean
