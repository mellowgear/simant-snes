// simlz: SimAnt's LZSS codec (the game's decompressor is $03:8467, reached through $02:8010 and $00:8D7E).
//
// Stream: u16 output size, u16 second word (see below), then groups of 8 items under a flag byte read
// highest bit first. Flag 0: one literal byte. Flag 1: two bytes b0 b1, distance d = (b0 | b1 << 8) >> 4,
// length (b0 & 15) + 3, copied from out[pos - 1 - d] (copies may overlap). The decoder stops when
// pos >= size, checked after every item, so the last match may run past size.
//
//   simlz d IN OUT                 decompress a stream file
//   simlz c IN OUT [variant]       compress a raw file
//   simlz test ROM LIST [variant]  LIST lines "bank addr": decompress each blob from the ROM, recompress,
//                                  report which ones come back byte-identical
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <algorithm>
#include <string>
#include <vector>

using Bytes = std::vector<uint8_t>;

static Bytes read_file(const char* p) {
    std::ifstream f(p, std::ios::binary);
    if (!f) { fprintf(stderr, "can't read %s\n", p); exit(1); }
    return Bytes(std::istreambuf_iterator<char>(f), {});
}
static void write_file(const char* p, const Bytes& b) {
    std::ofstream f(p, std::ios::binary);
    f.write((const char*)b.data(), b.size());
}

// Decode the stream at data[pos]; *used = stream length in bytes (header included).
static Bytes decompress(const Bytes& data, size_t pos = 0, size_t* used = nullptr) {
    size_t start = pos;
    unsigned size = data[pos] | data[pos + 1] << 8;
    pos += 4;
    Bytes out;
    while (out.size() < size) {
        uint8_t flags = data[pos++];
        for (int bit = 7; bit >= 0 && out.size() < size; bit--) {
            if (flags >> bit & 1) {
                unsigned w = data[pos] | data[pos + 1] << 8;
                pos += 2;
                size_t src = out.size() - 1 - (w >> 4);
                for (unsigned n = (w & 15) + 3; n--;) out.push_back(out[src++]);
            } else {
                out.push_back(data[pos++]);
            }
        }
    }
    if (used) *used = pos - start;
    return out;
}

constexpr int WINDOW = 4096, MAXLEN = 18, MINLEN = 3;

// Greedy encoders. variant: 0 = longest match, nearest wins ties; 1 = longest, farthest wins ties.
// size = the stream's declared size (normally raw.size()).
static Bytes compress(const Bytes& raw, unsigned size, unsigned word2, int variant) {
    Bytes out{uint8_t(size), uint8_t(size >> 8), uint8_t(word2), uint8_t(word2 >> 8)};
    size_t pos = 0, flagat = 0;
    int nbits = 8;
    while (pos < size) {
        if (nbits == 8) { flagat = out.size(); out.push_back(0); nbits = 0; }
        int best = 0, bestd = 0;
        size_t lo = pos > WINDOW ? pos - WINDOW : 0;
        for (size_t s = pos; s-- > lo;) {   // nearest first
            int n = 0;
            while (n < MAXLEN && pos + n < raw.size() && raw[s + n] == raw[pos + n]) n++;
            if (n > best || (variant == 1 && n == best && n >= MINLEN)) { best = n; bestd = int(pos - 1 - s); }
        }
        if (best >= MINLEN) {
            out[flagat] |= uint8_t(0x80 >> nbits);
            unsigned w = unsigned(bestd) << 4 | unsigned(best - MINLEN);
            out.push_back(uint8_t(w));
            out.push_back(uint8_t(w >> 8));
            pos += best;
        } else {
            out.push_back(raw[pos++]);
        }
        nbits++;
    }
    return out;
}

// Okumura LZSS.C encoder (binary search tree over a ring of N bytes), emitting SimAnt's item format.
// prefill: insert the F ring positions before the start, as LZSS.C does (fill byte = fill).
static int RING = WINDOW;
// Fix-ups: output position -> the original encoder's item there (len 1 = literal), for blobs whose
// original choices our tree search doesn't reproduce. FIXGEN = the original's items, to generate them.
#include <map>
struct Item { int dist, len; };
static std::map<size_t, Item> FIX, ORIG;
static bool FIXGEN = false;
static Bytes compress_tree(const Bytes& raw, unsigned size, unsigned word2, bool prefill, uint8_t fill) {
    const int N = RING, F = MAXLEN, THRESHOLD = 2, NIL = N;
    std::vector<uint8_t> text(N + F - 1, fill);
    std::vector<int> lson(N + 1, NIL), rson(N + 257, NIL), dad(N + 1, NIL);
    int match_pos = 0, match_len = 0;
    auto insert = [&](int r) {
        int cmp = 1, p = N + 1 + text[r];
        rson[r] = lson[r] = NIL;
        match_len = 0;
        for (;;) {
            if (cmp >= 0) {
                if (rson[p] != NIL) p = rson[p];
                else { rson[p] = r; dad[r] = p; return; }
            } else {
                if (lson[p] != NIL) p = lson[p];
                else { lson[p] = r; dad[r] = p; return; }
            }
            int i = 1;
            for (; i < F; i++)
                if ((cmp = text[r + i] - text[p + i]) != 0) break;
            if (i > match_len) { match_pos = p; match_len = i; if (i >= F) break; }
        }
        dad[r] = dad[p]; lson[r] = lson[p]; rson[r] = rson[p];
        dad[lson[p]] = r; dad[rson[p]] = r;
        if (rson[dad[p]] == p) rson[dad[p]] = r; else lson[dad[p]] = r;
        dad[p] = NIL;
    };
    auto remove = [&](int p) {
        if (dad[p] == NIL) return;
        int q;
        if (rson[p] == NIL) q = lson[p];
        else if (lson[p] == NIL) q = rson[p];
        else {
            q = lson[p];
            if (rson[q] != NIL) {
                while (rson[q] != NIL) q = rson[q];
                rson[dad[q]] = lson[q]; dad[lson[q]] = dad[q];
                lson[q] = lson[p]; dad[lson[p]] = q;
            }
            rson[q] = rson[p]; dad[rson[p]] = q;
        }
        dad[q] = dad[p];
        if (rson[dad[p]] == p) rson[dad[p]] = q; else lson[dad[p]] = q;
        dad[p] = NIL;
    };
    Bytes out{uint8_t(size), uint8_t(size >> 8), uint8_t(word2), uint8_t(word2 >> 8)}, code{0};
    size_t next = 0, limit = std::min<size_t>(raw.size(), size);
    uint8_t mask = 0x80;
    int s = 0, r = N - F, len = 0;
    while (len < F && next < limit) text[size_t(r + len++)] = raw[next++];
    if (prefill) for (int i = 1; i <= F; i++) insert(r - i);
    insert(r);
    size_t produced = 0;
    while (len > 0) {
        if (match_len > len && !getenv("CUT0")) {} else if (match_len > len) match_len = len;
        int dist = ((r - match_pos - 1) % N + N) % N;
        if (match_len <= THRESHOLD || size_t(dist) >= produced) match_len = 1;   // never reach before the start
        if (FIXGEN) {
            Item o = ORIG.at(produced);
            if (o.len != match_len || (o.len > 1 && o.dist != dist)) FIX[produced] = o;
        }
        auto f = FIX.find(produced);
        if (f != FIX.end()) { match_len = f->second.len; dist = f->second.dist; }
        if (match_len == 1) {
            code.push_back(text[size_t(r)]);
        } else {
            code[0] |= mask;
            unsigned w = unsigned(dist) << 4 | unsigned(match_len - 3);
            code.push_back(uint8_t(w)); code.push_back(uint8_t(w >> 8));
        }
        produced += size_t(match_len);
        mask >>= 1;
        if (!mask) { out.insert(out.end(), code.begin(), code.end()); code.assign(1, 0); mask = 0x80; }
        int last = match_len, i = 0;
        for (; i < last && next < limit; i++) {
            uint8_t c = raw[next++];
            remove(s);
            text[size_t(s)] = c;
            if (s < F - 1 && !getenv("NOMIRROR")) text[size_t(s + N)] = c;
            s = (s + 1) % N; r = (r + 1) % N;
            insert(r);
        }
        while (i++ < last) {
            remove(s);
            s = (s + 1) % N; r = (r + 1) % N;
            if (--len) insert(r);
        }
    }
    out.insert(out.end(), code.begin(), code.end());   // the original always writes the pending flag byte, even an empty one
    return out;
}

// Okumura tree over the whole input (no ring): node = absolute position mod N, strings compared in the input
// itself (zero padded past the end). Position p - W leaves the tree before p enters.
static Bytes compress_linear(const Bytes& raw0, unsigned size, unsigned word2, int W, uint8_t pad) {
    const int N = 8192, F = MAXLEN, NIL = -1;
    Bytes raw(raw0.begin(), raw0.begin() + std::min<size_t>(raw0.size(), size));
    size_t n = raw.size();
    raw.resize(n + F, pad);
    std::vector<int> lson(N, NIL), rson(N, NIL), dad(N, NIL), root(256, NIL);
    std::vector<long> posof(N, -1);
    long match_pos = 0; int match_len = 0;
    // node slot k holds absolute position posof[k]; dad == -2 marks a root child, with root[] by first byte
    const int ROOT = -2;
    auto at = [&](long p) { return int(p % N); };
    auto insert = [&](long r) {
        int k = at(r); posof[k] = r; lson[k] = rson[k] = NIL; match_len = 0;
        int c0 = raw[size_t(r)];
        if (root[c0] == NIL) { root[c0] = k; dad[k] = ROOT; return; }
        int p = root[c0], cmp = 1;
        for (;;) {
            int i = 1;
            for (; i < F; i++)
                if ((cmp = raw[size_t(r + i)] - raw[size_t(posof[p] + i)]) != 0) break;
            if (i > match_len) { match_pos = posof[p]; match_len = i; if (i >= F) break; }
            if (cmp >= 0) { if (rson[p] != NIL) p = rson[p]; else { rson[p] = k; dad[k] = p; return; } }
            else { if (lson[p] != NIL) p = lson[p]; else { lson[p] = k; dad[k] = p; return; } }
        }
        // replace p by k
        dad[k] = dad[p]; lson[k] = lson[p]; rson[k] = rson[p];
        if (lson[p] != NIL) dad[lson[p]] = k;
        if (rson[p] != NIL) dad[rson[p]] = k;
        if (dad[p] == ROOT) root[c0] = k; else if (rson[dad[p]] == p) rson[dad[p]] = k; else lson[dad[p]] = k;
        dad[p] = NIL;
    };
    auto setchild = [&](int parent, int old, int nw, int c0) {
        if (parent == ROOT) root[c0] = nw;
        else if (rson[parent] == old) rson[parent] = nw; else lson[parent] = nw;
        if (nw != NIL) dad[nw] = parent;
    };
    auto remove = [&](long pos) {
        int p = at(pos);
        if (posof[p] != pos || dad[p] == NIL) return;
        int c0 = raw[size_t(pos)], q;
        if (rson[p] == NIL) q = lson[p];
        else if (lson[p] == NIL) q = rson[p];
        else {
            q = lson[p];
            if (rson[q] != NIL) {
                while (rson[q] != NIL) q = rson[q];
                rson[dad[q]] = lson[q]; if (lson[q] != NIL) dad[lson[q]] = dad[q];
                lson[q] = lson[p]; dad[lson[p]] = q;
            }
            rson[q] = rson[p]; dad[rson[p]] = q;
        }
        setchild(dad[p], p, q, c0);
        dad[p] = NIL;
    };
    Bytes out{uint8_t(size), uint8_t(size >> 8), uint8_t(word2), uint8_t(word2 >> 8)}, code{0};
    uint8_t mask = 0x80;
    long r = 0;
    insert(0);
    while (size_t(r) < n) {
        int len = match_len;
        long dist = r - 1 - match_pos;
        if (len <= 2 || dist < 0 || dist > 4095) {
            len = 1; code.push_back(raw[size_t(r)]);
        } else {
            code[0] |= mask;
            unsigned w = unsigned(dist) << 4 | unsigned(len - 3);
            code.push_back(uint8_t(w)); code.push_back(uint8_t(w >> 8));
        }
        mask >>= 1;
        if (!mask) { out.insert(out.end(), code.begin(), code.end()); code.assign(1, 0); mask = 0x80; }
        for (int i = 0; i < len; i++) {
            r++;
            if (r - W >= 0) remove(r - W);
            if (size_t(r) < n) insert(r);
        }
    }
    if (code.size() > 1) out.insert(out.end(), code.begin(), code.end());
    return out;
}

int main(int argc, char** argv) {
    if (argc < 4) { fprintf(stderr, "usage: simlz d|c|test ...\n"); return 1; }
    std::string cmd = argv[1];
    int variant = argc > 4 && cmd != "c" ? atoi(argv[4]) : 0;
    if (getenv("RING")) RING = atoi(getenv("RING"));
    if (cmd == "d") {
        write_file(argv[3], decompress(read_file(argv[2])));
    } else if (cmd == "c") {
        // c IN OUT [FIX]: the game's format; FIX = fix-up file from mkfix (used only when IN is the original data)
        Bytes raw = read_file(argv[2]);
        if (argc > 4) {
            FILE* fi = fopen(argv[4], "r");
            char line[256];
            while (fi && fgets(line, sizeof line, fi)) {
                size_t pos; int d, n;
                if (line[0] != '#' && sscanf(line, "%zu %d %d", &pos, &d, &n) == 3) FIX[pos] = {d, n};
            }
            if (fi) fclose(fi);
        }
        Bytes enc = compress_tree(raw, unsigned(raw.size()), 0, false, 0);
        unsigned word2 = unsigned(enc.size() - 4);   // header word 2 = stream length after the header
        enc[2] = uint8_t(word2); enc[3] = uint8_t(word2 >> 8);
        write_file(argv[3], enc);
    } else if (cmd == "enc") {   // enc ROM BANK:ADDR variant OUT: re-encode one ROM blob (for diffing)
        Bytes rom = read_file(argv[2]);
        unsigned bank, addr;
        sscanf(argv[3], "%x:%x", &bank, &addr);
        size_t off = size_t(bank & 0x7F) * 0x8000 + (addr & 0x7FFF);
        Bytes raw = decompress(rom, off);
        unsigned size = rom[off] | rom[off + 1] << 8, word2 = rom[off + 2] | rom[off + 3] << 8;
        int v = atoi(argv[4]);
        write_file(argv[5], v == 6 ? compress_linear(raw, size, word2, getenv("WIN") ? atoi(getenv("WIN")) : 4096, 0) : v < 2 ? compress(raw, size, word2, v) : compress_tree(raw, size, word2, v & 1, v >= 4 ? 0x20 : 0));
    } else if (cmd == "mkfix") {   // mkfix ROM BANK:ADDR OUT.fix: the fix-ups that make blob BANK:ADDR exact
        Bytes rom = read_file(argv[2]);
        unsigned bank, addr;
        sscanf(argv[3], "%x:%x", &bank, &addr);
        size_t off = size_t(bank & 0x7F) * 0x8000 + (addr & 0x7FFF), used;
        Bytes raw = decompress(rom, off, &used);
        unsigned size = rom[off] | rom[off + 1] << 8;
        // the original's items
        size_t p = off + 4, out = 0;
        while (out < size) {
            uint8_t fl = rom[p++];
            for (int b = 7; b >= 0 && out < size; b--) {
                if (fl >> b & 1) { unsigned w = rom[p] | rom[p + 1] << 8; p += 2; ORIG[out] = {int(w >> 4), int(w & 15) + 3}; out += (w & 15) + 3; }
                else { ORIG[out] = {0, 1}; p++; out++; }
            }
        }
        FIXGEN = true;
        raw.resize(size);
        Bytes enc = compress_tree(raw, size, unsigned(rom[off + 2] | rom[off + 3] << 8), false, 0);
        used = size_t(rom[off + 2] | rom[off + 3] << 8) + 4;
        bool same = enc.size() == used && std::equal(enc.begin(), enc.end(), rom.begin() + long(off));
        FILE* fo = fopen(argv[4], "w");
        fprintf(fo, "# simlz fix-ups for %02X:%04X: output position, distance, length (1 = literal)\n", bank, addr);
        for (auto& [pos, it] : FIX) fprintf(fo, "%zu %d %d\n", pos, it.dist, it.len);
        fclose(fo);
        printf("%02X:%04X %zu fix-ups, %s\n", bank, addr, FIX.size(), same ? "exact" : "NOT EXACT");
        return same ? 0 : 1;
    } else if (cmd == "test") {
        Bytes rom = read_file(argv[2]);
        FILE* f = fopen(argv[3], "r");
        unsigned bank, addr;
        int ok = 0, total = 0;
        while (fscanf(f, "%x %x", &bank, &addr) == 2) {
            size_t off = size_t(bank & 0x7F) * 0x8000 + (addr & 0x7FFF), used;
            Bytes raw = decompress(rom, off, &used);
            unsigned size = rom[off] | rom[off + 1] << 8, word2 = rom[off + 2] | rom[off + 3] << 8;
            Bytes enc = variant == 6 ? compress_linear(raw, size, word2, getenv("WIN") ? atoi(getenv("WIN")) : 4096, 0)
                      : variant < 2 ? compress(raw, size, word2, variant)
                                    : compress_tree(raw, size, word2, variant & 1, variant >= 4 ? 0x20 : 0);
            bool same = enc.size() == used && std::equal(enc.begin(), enc.end(), rom.begin() + long(off));
            total++;
            ok += same;
            if (!same) {
                size_t i = 0;
                while (i < enc.size() && i < used && enc[i] == rom[off + i]) i++;
                printf("%02X:%04X size %u stream %zu ours %zu first diff at %zu (word2 %04X)\n", bank, addr, size,
                       used, enc.size(), i, word2);
            }
        }
        printf("variant %d: %d/%d byte-identical\n", variant, ok, total);
    }
    return 0;
}
