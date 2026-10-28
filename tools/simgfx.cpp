// simgfx: SNES tile graphics <-> indexed PNG, for SimAnt's build. Pixel indices are kept exactly, so
// png -> tiles reproduces the original bytes; the palette only makes the PNG viewable.
//
//   simgfx topng  --bpp 1|2|4|8|m7 [--width TILES] [--pal FILE.pal [--row N]] IN.bin OUT.png
//   simgfx frompng --bpp 1|2|4|8|m7 [--count TILES] IN.png OUT.bin
//
// Formats: 2/4/8 bpp = SNES planar tiles (8x8; 16/32/64 bytes; bitplane pairs interleaved per row).
// 1 bpp = 8 bytes per tile, one byte per row, bit 7 leftmost (the bitmap-text font at $06:E600).
// m7 = Mode 7 VRAM image: 32 KB of words, low byte = tile map entry (128x128), high byte = 8bpp
// chunky pixel data of 256 tiles; topng writes the 256 tiles (16 wide) and frompng needs the map:
// use `m7split`/`m7join` to separate and rejoin the halves.
//   simgfx m7split IN.bin MAP.bin TILES.bin      simgfx m7join MAP.bin TILES.bin OUT.bin
// A .pal file is raw CGRAM: little-endian 0BBBBBGGGGGRRRRR words. --row N picks the 2^bpp-colour row.
// The PNG is 8-bit indexed (colour type 3) with a PLTE; frompng reads indices from colour type 3,
// or the gray level of an 8-bit grayscale PNG scaled to the bpp range.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <stdexcept>
#include <string>
#include <vector>
#include <zlib.h>

using Bytes = std::vector<uint8_t>;

static Bytes read_file(const std::string& p) {
    std::ifstream f(p, std::ios::binary);
    if (!f) throw std::runtime_error(p + ": can't open");
    return Bytes(std::istreambuf_iterator<char>(f), {});
}
static void write_file(const std::string& p, const Bytes& b) {
    std::ofstream f(p, std::ios::binary);
    if (!f) throw std::runtime_error(p + ": can't write");
    f.write((const char*)b.data(), std::streamsize(b.size()));
}

// ---- PNG (8-bit indexed or gray, no interlace)
static void put32(Bytes& b, uint32_t v) { for (int i = 3; i >= 0; i--) b.push_back(uint8_t(v >> (8 * i))); }
static void chunk(Bytes& png, const char* type, const Bytes& data) {
    put32(png, uint32_t(data.size()));
    Bytes td(type, type + 4);
    td.insert(td.end(), data.begin(), data.end());
    png.insert(png.end(), td.begin(), td.end());
    put32(png, uint32_t(crc32(0, td.data(), uInt(td.size()))));
}
static void write_png(const std::string& path, int w, int h, const Bytes& px, const std::vector<uint32_t>& rgb) {
    Bytes png = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A}, ihdr;
    put32(ihdr, uint32_t(w)); put32(ihdr, uint32_t(h));
    ihdr.insert(ihdr.end(), {8, 3, 0, 0, 0});
    chunk(png, "IHDR", ihdr);
    Bytes plte;
    for (uint32_t c : rgb) plte.insert(plte.end(), {uint8_t(c >> 16), uint8_t(c >> 8), uint8_t(c)});
    chunk(png, "PLTE", plte);
    Bytes raw;
    for (int y = 0; y < h; y++) { raw.push_back(0); raw.insert(raw.end(), px.begin() + y * w, px.begin() + (y + 1) * w); }
    uLongf n = compressBound(uLong(raw.size()));
    Bytes z(n);
    compress2(z.data(), &n, raw.data(), uLong(raw.size()), 9);
    z.resize(n);
    chunk(png, "IDAT", z);
    chunk(png, "IEND", {});
    write_file(path, png);
}
static Bytes read_png(const std::string& path, int& w, int& h, int& ctype) {
    Bytes b = read_file(path), z;
    size_t p = 8;
    int depth = 0;
    while (p + 8 <= b.size()) {
        uint32_t len = uint32_t(b[p]) << 24 | b[p + 1] << 16 | b[p + 2] << 8 | b[p + 3];
        std::string t(b.begin() + long(p) + 4, b.begin() + long(p) + 8);
        const uint8_t* d = &b[p + 8];
        if (t == "IHDR") {
            w = d[0] << 24 | d[1] << 16 | d[2] << 8 | d[3];
            h = d[4] << 24 | d[5] << 16 | d[6] << 8 | d[7];
            depth = d[8]; ctype = d[9];
            if (depth != 8 || (ctype != 3 && ctype != 0) || d[12]) throw std::runtime_error(path + ": need 8-bit indexed or gray, no interlace");
        } else if (t == "IDAT") {
            z.insert(z.end(), d, d + len);
        }
        p += 12 + len;
    }
    Bytes raw(size_t(h) * (size_t(w) + 1));
    uLongf n = uLongf(raw.size());
    if (uncompress(raw.data(), &n, z.data(), uLong(z.size())) != Z_OK) throw std::runtime_error(path + ": bad IDAT");
    Bytes px(size_t(w) * size_t(h));
    std::vector<uint8_t> prev(size_t(w), 0);
    for (int y = 0; y < h; y++) {
        uint8_t f = raw[size_t(y) * (size_t(w) + 1)];
        uint8_t* row = &raw[size_t(y) * (size_t(w) + 1) + 1];
        for (int x = 0; x < w; x++) {
            int a = x ? row[x - 1] : 0, up = prev[size_t(x)], c = x ? prev[size_t(x) - 1] : 0, v = row[x];
            switch (f) {
                case 1: v += a; break;
                case 2: v += up; break;
                case 3: v += (a + up) / 2; break;
                case 4: { int pp = a + up - c, pa = abs(pp - a), pb = abs(pp - up), pc = abs(pp - c);
                          v += (pa <= pb && pa <= pc) ? a : pb <= pc ? up : c; break; }
            }
            row[x] = uint8_t(v);
        }
        std::copy(row, row + w, prev.begin());
        std::copy(row, row + w, px.begin() + long(y) * w);
    }
    return px;
}

// ---- tiles
static int tile_bytes(int bpp) { return 8 * bpp; }
static int plane_off(int bpp, int pl, int y) { return bpp == 1 ? y : (pl / 2) * 16 + y * 2 + (pl & 1); }
static void decode_tile(const uint8_t* t, int bpp, uint8_t out[64]) {
    for (int y = 0; y < 8; y++)
        for (int x = 0; x < 8; x++) {
            int v = 0;
            for (int pl = 0; pl < bpp; pl++) v |= ((t[plane_off(bpp, pl, y)] >> (7 - x)) & 1) << pl;
            out[y * 8 + x] = uint8_t(v);
        }
}
static void encode_tile(const uint8_t in[64], int bpp, uint8_t* t) {
    memset(t, 0, size_t(tile_bytes(bpp)));
    for (int y = 0; y < 8; y++)
        for (int x = 0; x < 8; x++)
            for (int pl = 0; pl < bpp; pl++)
                if (in[y * 8 + x] >> pl & 1) t[plane_off(bpp, pl, y)] |= uint8_t(0x80 >> x);
}

static std::vector<uint32_t> palette(const std::string& file, int row, int colors) {
    std::vector<uint32_t> rgb;
    if (file.empty()) {
        for (int i = 0; i < colors; i++) { uint32_t g = uint32_t(i * 255 / (colors - 1)); rgb.push_back(g << 16 | g << 8 | g); }
        return rgb;
    }
    Bytes p = read_file(file);
    for (int i = 0; i < colors; i++) {
        size_t o = size_t(row * colors + i) * 2;
        unsigned c = o + 1 < p.size() ? unsigned(p[o] | p[o + 1] << 8) : 0;
        auto s = [](unsigned v) { return uint32_t((v << 3) | (v >> 2)); };
        rgb.push_back(s(c & 31) << 16 | s(c >> 5 & 31) << 8 | s(c >> 10 & 31));
    }
    return rgb;
}

int main(int argc, char** argv) try {
    if (argc < 2) throw std::runtime_error("usage: see the comment at the top of simgfx.cpp");
    std::string cmd = argv[1], bpparg = "4", pal;
    int width = 16, row = 0, count = -1;
    std::vector<std::string> pos;
    for (int i = 2; i < argc; i++) {
        std::string a = argv[i];
        if (a == "--bpp") bpparg = argv[++i];
        else if (a == "--width") width = atoi(argv[++i]);
        else if (a == "--pal") pal = argv[++i];
        else if (a == "--row") row = atoi(argv[++i]);
        else if (a == "--count") count = atoi(argv[++i]);
        else pos.push_back(a);
    }
    bool m7 = bpparg == "m7";
    int bpp = m7 ? 8 : atoi(bpparg.c_str());
    if (cmd == "m7split" || cmd == "m7join") {
        if (cmd == "m7split") {
            Bytes in = read_file(pos.at(0)), map, tiles;
            for (size_t i = 0; i + 1 < in.size(); i += 2) { map.push_back(in[i]); tiles.push_back(in[i + 1]); }
            write_file(pos.at(1), map); write_file(pos.at(2), tiles);
        } else {
            Bytes map = read_file(pos.at(0)), tiles = read_file(pos.at(1)), out;
            for (size_t i = 0; i < map.size(); i++) { out.push_back(map[i]); out.push_back(i < tiles.size() ? tiles[i] : 0); }
            write_file(pos.at(2), out);
        }
        return 0;
    }
    if (bpp != 1 && bpp != 2 && bpp != 4 && bpp != 8) throw std::runtime_error("--bpp must be 1, 2, 4, 8 or m7");
    int colors = 1 << bpp;
    if (cmd == "topng") {
        Bytes in = read_file(pos.at(0));
        int ntiles = m7 ? int(in.size()) / 64 : int(in.size()) / tile_bytes(bpp);
        int rows = (ntiles + width - 1) / width, w = width * 8, h = rows * 8;
        Bytes px(size_t(w) * size_t(h), 0);
        for (int t = 0; t < ntiles; t++) {
            uint8_t p[64];
            if (m7) memcpy(p, &in[size_t(t) * 64], 64);   // chunky 8bpp (after m7split)
            else decode_tile(&in[size_t(t) * size_t(tile_bytes(bpp))], bpp, p);
            for (int y = 0; y < 8; y++)
                for (int x = 0; x < 8; x++) px[size_t((t / width) * 8 + y) * size_t(w) + size_t((t % width) * 8 + x)] = p[y * 8 + x];
        }
        write_png(pos.at(1), w, h, px, palette(pal, row, colors));
    } else if (cmd == "frompng") {
        int w, h, ctype;
        Bytes px = read_png(pos.at(0), w, h, ctype);
        if (w % 8 || h % 8) throw std::runtime_error("image size must be a multiple of 8");
        int tw = w / 8, ntiles = count >= 0 ? count : tw * (h / 8);
        Bytes out;
        for (int t = 0; t < ntiles; t++) {
            uint8_t p[64];
            for (int y = 0; y < 8; y++)
                for (int x = 0; x < 8; x++) {
                    int v = px[size_t((t / tw) * 8 + y) * size_t(w) + size_t((t % tw) * 8 + x)];
                    if (ctype == 0) v = v * (colors - 1) / 255;
                    if (v >= colors) throw std::runtime_error("pixel index out of range for --bpp");
                    p[y * 8 + x] = uint8_t(v);
                }
            if (m7) out.insert(out.end(), p, p + 64);
            else { uint8_t tb[64]; encode_tile(p, bpp, tb); out.insert(out.end(), tb, tb + tile_bytes(bpp)); }
        }
        write_file(pos.at(1), out);
    } else {
        throw std::runtime_error("unknown command " + cmd);
    }
    return 0;
} catch (const std::exception& e) {
    fprintf(stderr, "simgfx: %s\n", e.what());
    return 1;
}
