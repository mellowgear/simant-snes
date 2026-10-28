# Instructions

Needs cc65 from git (`make -C cc65 bin`), a C++17 compiler, zlib and make.

```sh
make CC65=/path/to/cc65/bin           # builds simant.sfc; no ROM needed
```

To verify, `make compare` checks simant.sfc against sha1 `b0f4468c99a010aff44ae165893cca5e4c242771`
(prints `simant.sfc: OK`). No ROM is needed or kept; only its hash, in `roms.sha1`.
