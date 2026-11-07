# Instructions

Needs git, make, a C++17 compiler and zlib.

```sh
make            # builds simant.sfc; no ROM needed
make compare    # prints "simant.sfc: OK"
```

The first `make` fetches cc65 (git, pinned revision in the Makefile) into `deps/` and builds it, the way
fetches its dependencies. To use your own build: `make CC65=/path/to/cc65/bin`.

`make compare` checks simant.sfc against sha1 `b0f4468c99a010aff44ae165893cca5e4c242771`. No ROM is needed
or kept, only its hash in `roms.sha1`. GitHub Actions runs the same build and compare on every push.
