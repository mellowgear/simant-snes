// spcasm: a small two-pass SPC700 assembler for SimAnt's sound driver (audio/driver.s).
//
//   spcasm IN.s OUT.bin
//
// Syntax (Sony mnemonics): #$xx immediate, $xx direct page, !label / !$xxxx absolute, +x/+y indexing,
// [dp+x] and [dp]+y indirect, [!abs+x] for jmp, $aaaa.b absolute bit (mov1/and1/or1/eor1, /m = inverted),
// $xx.b dp bit (set1/clr1/bbs/bbc). Branch operands are labels. Directives: .org, .byte, .word,
// 'name = value', 'label:'. Values: $hex, decimal, a label, or label+n / label-n.
// Output: the bytes from the lowest to the highest address written.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <algorithm>
#include <map>
#include <regex>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

struct Op { int code; const char* mn; const char* fmt; };
static const Op OPS[] = {
    {0x00, "nop", "-"},
    {0x01, "tcall0", "-"},
    {0x02, "set1", "d.0"},
    {0x03, "bbs", "d.0,r"},
    {0x04, "or", "a,d"},
    {0x05, "or", "a,!a"},
    {0x06, "or", "a,(x)"},
    {0x07, "or", "a,[d+x]"},
    {0x08, "or", "a,#i"},
    {0x09, "or", "d,d2"},
    {0x0A, "or1", "c,m"},
    {0x0B, "asl", "d"},
    {0x0C, "asl", "!a"},
    {0x0D, "push", "p"},
    {0x0E, "tset1", "!a"},
    {0x0F, "brk", "-"},
    {0x10, "bpl", "r"},
    {0x11, "tcall1", "-"},
    {0x12, "clr1", "d.0"},
    {0x13, "bbc", "d.0,r"},
    {0x14, "or", "a,d+x"},
    {0x15, "or", "a,!a+x"},
    {0x16, "or", "a,!a+y"},
    {0x17, "or", "a,[d]+y"},
    {0x18, "or", "d,#i"},
    {0x19, "or", "(x),(y)"},
    {0x1A, "decw", "d"},
    {0x1B, "asl", "d+x"},
    {0x1C, "asl", "a"},
    {0x1D, "dec", "x"},
    {0x1E, "cmp", "x,!a"},
    {0x1F, "jmp", "[!a+x]"},
    {0x20, "clrp", "-"},
    {0x21, "tcall2", "-"},
    {0x22, "set1", "d.1"},
    {0x23, "bbs", "d.1,r"},
    {0x24, "and", "a,d"},
    {0x25, "and", "a,!a"},
    {0x26, "and", "a,(x)"},
    {0x27, "and", "a,[d+x]"},
    {0x28, "and", "a,#i"},
    {0x29, "and", "d,d2"},
    {0x2A, "or1", "c,/m"},
    {0x2B, "rol", "d"},
    {0x2C, "rol", "!a"},
    {0x2D, "push", "a"},
    {0x2E, "cbne", "d,r"},
    {0x2F, "bra", "r"},
    {0x30, "bmi", "r"},
    {0x31, "tcall3", "-"},
    {0x32, "clr1", "d.1"},
    {0x33, "bbc", "d.1,r"},
    {0x34, "and", "a,d+x"},
    {0x35, "and", "a,!a+x"},
    {0x36, "and", "a,!a+y"},
    {0x37, "and", "a,[d]+y"},
    {0x38, "and", "d,#i"},
    {0x39, "and", "(x),(y)"},
    {0x3A, "incw", "d"},
    {0x3B, "rol", "d+x"},
    {0x3C, "rol", "a"},
    {0x3D, "inc", "x"},
    {0x3E, "cmp", "x,d"},
    {0x3F, "call", "!a"},
    {0x40, "setp", "-"},
    {0x41, "tcall4", "-"},
    {0x42, "set1", "d.2"},
    {0x43, "bbs", "d.2,r"},
    {0x44, "eor", "a,d"},
    {0x45, "eor", "a,!a"},
    {0x46, "eor", "a,(x)"},
    {0x47, "eor", "a,[d+x]"},
    {0x48, "eor", "a,#i"},
    {0x49, "eor", "d,d2"},
    {0x4A, "and1", "c,m"},
    {0x4B, "lsr", "d"},
    {0x4C, "lsr", "!a"},
    {0x4D, "push", "x"},
    {0x4E, "tclr1", "!a"},
    {0x4F, "pcall", "u"},
    {0x50, "bvc", "r"},
    {0x51, "tcall5", "-"},
    {0x52, "clr1", "d.2"},
    {0x53, "bbc", "d.2,r"},
    {0x54, "eor", "a,d+x"},
    {0x55, "eor", "a,!a+x"},
    {0x56, "eor", "a,!a+y"},
    {0x57, "eor", "a,[d]+y"},
    {0x58, "eor", "d,#i"},
    {0x59, "eor", "(x),(y)"},
    {0x5A, "cmpw", "ya,d"},
    {0x5B, "lsr", "d+x"},
    {0x5C, "lsr", "a"},
    {0x5D, "mov", "x,a"},
    {0x5E, "cmp", "y,!a"},
    {0x5F, "jmp", "!a"},
    {0x60, "clrc", "-"},
    {0x61, "tcall6", "-"},
    {0x62, "set1", "d.3"},
    {0x63, "bbs", "d.3,r"},
    {0x64, "cmp", "a,d"},
    {0x65, "cmp", "a,!a"},
    {0x66, "cmp", "a,(x)"},
    {0x67, "cmp", "a,[d+x]"},
    {0x68, "cmp", "a,#i"},
    {0x69, "cmp", "d,d2"},
    {0x6A, "and1", "c,/m"},
    {0x6B, "ror", "d"},
    {0x6C, "ror", "!a"},
    {0x6D, "push", "y"},
    {0x6E, "dbnz", "d,r"},
    {0x6F, "ret", "-"},
    {0x70, "bvs", "r"},
    {0x71, "tcall7", "-"},
    {0x72, "clr1", "d.3"},
    {0x73, "bbc", "d.3,r"},
    {0x74, "cmp", "a,d+x"},
    {0x75, "cmp", "a,!a+x"},
    {0x76, "cmp", "a,!a+y"},
    {0x77, "cmp", "a,[d]+y"},
    {0x78, "cmp", "d,#i"},
    {0x79, "cmp", "(x),(y)"},
    {0x7A, "addw", "ya,d"},
    {0x7B, "ror", "d+x"},
    {0x7C, "ror", "a"},
    {0x7D, "mov", "a,x"},
    {0x7E, "cmp", "y,d"},
    {0x7F, "reti", "-"},
    {0x80, "setc", "-"},
    {0x81, "tcall8", "-"},
    {0x82, "set1", "d.4"},
    {0x83, "bbs", "d.4,r"},
    {0x84, "adc", "a,d"},
    {0x85, "adc", "a,!a"},
    {0x86, "adc", "a,(x)"},
    {0x87, "adc", "a,[d+x]"},
    {0x88, "adc", "a,#i"},
    {0x89, "adc", "d,d2"},
    {0x8A, "eor1", "c,m"},
    {0x8B, "dec", "d"},
    {0x8C, "dec", "!a"},
    {0x8D, "mov", "y,#i"},
    {0x8E, "pop", "p"},
    {0x8F, "mov", "d,#i"},
    {0x90, "bcc", "r"},
    {0x91, "tcall9", "-"},
    {0x92, "clr1", "d.4"},
    {0x93, "bbc", "d.4,r"},
    {0x94, "adc", "a,d+x"},
    {0x95, "adc", "a,!a+x"},
    {0x96, "adc", "a,!a+y"},
    {0x97, "adc", "a,[d]+y"},
    {0x98, "adc", "d,#i"},
    {0x99, "adc", "(x),(y)"},
    {0x9A, "subw", "ya,d"},
    {0x9B, "dec", "d+x"},
    {0x9C, "dec", "a"},
    {0x9D, "mov", "x,sp"},
    {0x9E, "div", "ya,x"},
    {0x9F, "xcn", "a"},
    {0xA0, "ei", "-"},
    {0xA1, "tcall10", "-"},
    {0xA2, "set1", "d.5"},
    {0xA3, "bbs", "d.5,r"},
    {0xA4, "sbc", "a,d"},
    {0xA5, "sbc", "a,!a"},
    {0xA6, "sbc", "a,(x)"},
    {0xA7, "sbc", "a,[d+x]"},
    {0xA8, "sbc", "a,#i"},
    {0xA9, "sbc", "d,d2"},
    {0xAA, "mov1", "c,m"},
    {0xAB, "inc", "d"},
    {0xAC, "inc", "!a"},
    {0xAD, "cmp", "y,#i"},
    {0xAE, "pop", "a"},
    {0xAF, "mov", "(x)+,a"},
    {0xB0, "bcs", "r"},
    {0xB1, "tcall11", "-"},
    {0xB2, "clr1", "d.5"},
    {0xB3, "bbc", "d.5,r"},
    {0xB4, "sbc", "a,d+x"},
    {0xB5, "sbc", "a,!a+x"},
    {0xB6, "sbc", "a,!a+y"},
    {0xB7, "sbc", "a,[d]+y"},
    {0xB8, "sbc", "d,#i"},
    {0xB9, "sbc", "(x),(y)"},
    {0xBA, "movw", "ya,d"},
    {0xBB, "inc", "d+x"},
    {0xBC, "inc", "a"},
    {0xBD, "mov", "sp,x"},
    {0xBE, "das", "a"},
    {0xBF, "mov", "a,(x)+"},
    {0xC0, "di", "-"},
    {0xC1, "tcall12", "-"},
    {0xC2, "set1", "d.6"},
    {0xC3, "bbs", "d.6,r"},
    {0xC4, "mov", "d,a"},
    {0xC5, "mov", "!a,a"},
    {0xC6, "mov", "(x),a"},
    {0xC7, "mov", "[d+x],a"},
    {0xC8, "cmp", "x,#i"},
    {0xC9, "mov", "!a,x"},
    {0xCA, "mov1", "m,c"},
    {0xCB, "mov", "d,y"},
    {0xCC, "mov", "!a,y"},
    {0xCD, "mov", "x,#i"},
    {0xCE, "pop", "x"},
    {0xCF, "mul", "ya"},
    {0xD0, "bne", "r"},
    {0xD1, "tcall13", "-"},
    {0xD2, "clr1", "d.6"},
    {0xD3, "bbc", "d.6,r"},
    {0xD4, "mov", "d+x,a"},
    {0xD5, "mov", "!a+x,a"},
    {0xD6, "mov", "!a+y,a"},
    {0xD7, "mov", "[d]+y,a"},
    {0xD8, "mov", "d,x"},
    {0xD9, "mov", "d+y,x"},
    {0xDA, "movw", "d,ya"},
    {0xDB, "mov", "d+x,y"},
    {0xDC, "dec", "y"},
    {0xDD, "mov", "a,y"},
    {0xDE, "cbne", "d+x,r"},
    {0xDF, "daa", "a"},
    {0xE0, "clrv", "-"},
    {0xE1, "tcall14", "-"},
    {0xE2, "set1", "d.7"},
    {0xE3, "bbs", "d.7,r"},
    {0xE4, "mov", "a,d"},
    {0xE5, "mov", "a,!a"},
    {0xE6, "mov", "a,(x)"},
    {0xE7, "mov", "a,[d+x]"},
    {0xE8, "mov", "a,#i"},
    {0xE9, "mov", "x,!a"},
    {0xEA, "not1", "m"},
    {0xEB, "mov", "y,d"},
    {0xEC, "mov", "y,!a"},
    {0xED, "notc", "-"},
    {0xEE, "pop", "y"},
    {0xEF, "sleep", "-"},
    {0xF0, "beq", "r"},
    {0xF1, "tcall15", "-"},
    {0xF2, "clr1", "d.7"},
    {0xF3, "bbc", "d.7,r"},
    {0xF4, "mov", "a,d+x"},
    {0xF5, "mov", "a,!a+x"},
    {0xF6, "mov", "a,!a+y"},
    {0xF7, "mov", "a,[d]+y"},
    {0xF8, "mov", "x,d"},
    {0xF9, "mov", "x,d+y"},
    {0xFA, "mov", "d,d2"},
    {0xFB, "mov", "y,d+x"},
    {0xFC, "inc", "y"},
    {0xFD, "mov", "y,a"},
    {0xFE, "dbnz", "y,r"},
    {0xFF, "stop", "-"}
};

static std::map<std::string, long> syms;
static bool final_pass = false;

static std::string trim(std::string s) {
    size_t a = s.find_first_not_of(" \t"), b = s.find_last_not_of(" \t\r");
    return a == std::string::npos ? "" : s.substr(a, b - a + 1);
}
static long term(const std::string& t) {
    if (t.empty()) throw std::runtime_error("empty value");
    if (t[0] == '$') return strtol(t.c_str() + 1, nullptr, 16);
    if (isdigit((unsigned char)t[0])) return strtol(t.c_str(), nullptr, 10);
    auto it = syms.find(t);
    if (it != syms.end()) return it->second;
    if (final_pass) throw std::runtime_error("undefined symbol " + t);
    return 0;
}
static long val(std::string t) {   // term ([+-] term)*
    t = trim(t);
    long v = 0; int sign = 1; std::string cur;
    for (size_t i = 0; i <= t.size(); i++) {
        if (i == t.size() || ((t[i] == '+' || t[i] == '-') && !cur.empty())) {
            v += sign * term(trim(cur)); cur.clear();
            if (i < t.size()) sign = t[i] == '+' ? 1 : -1;
        } else cur += t[i];
    }
    return v;
}
static std::vector<std::string> split(const std::string& s) {
    std::vector<std::string> r; std::string cur; int dep = 0;
    for (char ch : s) {
        if (ch == '(' || ch == '[') dep++;
        if (ch == ')' || ch == ']') dep--;
        if (ch == ',' && dep == 0) { r.push_back(trim(cur)); cur.clear(); } else cur += ch;
    }
    r.push_back(trim(cur));
    return r;
}

struct Val { char kind; std::string text; int bit; };   // kind: d (dp/imm byte), a (abs), m (abs.bit)

static void norm(const std::vector<std::string>& ops, std::vector<std::string>& fs, std::vector<Val>& vals) {
    static const std::regex inv_m(R"(/(\$[0-9A-Fa-f]{4}|\w+)\.(\d))"), abs_m(R"((\$[0-9A-Fa-f]{4})\.(\d))"),
        dp_b(R"((\$[0-9A-Fa-f]{1,2}|\w+)\.(\d))"), ind_ax(R"(\[!(\S+)\+x\])"), ind_dx(R"(\[(\S+)\+x\])"),
        ind_dy(R"(\[(\S+)\]\+y)"), absx(R"(!(\S+?)(\+[xy])?)"), dpx(R"((\S+?)(\+[xy])?)");
    for (const std::string& t : ops) {
        std::smatch m;
        if (t == "a" || t == "x" || t == "y" || t == "ya" || t == "sp" || t == "p" || t == "c" || t == "(x)" ||
            t == "(y)" || t == "(x)+") { fs.push_back(t); continue; }
        if (std::regex_match(t, m, inv_m)) { fs.push_back("/m"); vals.push_back({'m', m[1], std::stoi(m[2])}); continue; }
        if (std::regex_match(t, m, abs_m)) { fs.push_back("m"); vals.push_back({'m', m[1], std::stoi(m[2])}); continue; }
        if (std::regex_match(t, m, dp_b)) { fs.push_back("d." + m[2].str()); vals.push_back({'d', m[1], 0}); continue; }
        if (t[0] == '#') { fs.push_back("#i"); vals.push_back({'d', t.substr(1), 0}); continue; }
        if (std::regex_match(t, m, ind_ax)) { fs.push_back("[!a+x]"); vals.push_back({'a', m[1], 0}); continue; }
        if (std::regex_match(t, m, ind_dx)) { fs.push_back("[d+x]"); vals.push_back({'d', m[1], 0}); continue; }
        if (std::regex_match(t, m, ind_dy)) { fs.push_back("[d]+y"); vals.push_back({'d', m[1], 0}); continue; }
        if (std::regex_match(t, m, absx)) { fs.push_back("!a" + m[2].str()); vals.push_back({'a', m[1], 0}); continue; }
        std::regex_match(t, m, dpx);
        fs.push_back("d" + m[2].str()); vals.push_back({'d', m[1], 0});
    }
}

int main(int argc, char** argv) try {
    if (argc != 3) throw std::runtime_error("usage: spcasm IN.s OUT.bin");
    std::ifstream in(argv[1]);
    if (!in) throw std::runtime_error(std::string(argv[1]) + ": can't open");
    std::vector<std::string> lines; std::string l;
    while (std::getline(in, l)) lines.push_back(l);
    std::map<std::string, int> enc;
    for (const Op& o : OPS) enc[std::string(o.mn) + " " + o.fmt] = o.code;
    const std::vector<std::string> branches = {"bpl", "bmi", "bvc", "bvs", "bcc", "bcs", "bne", "beq", "bra", "bbs", "bbc", "cbne", "dbnz"};
    std::map<long, uint8_t> out;
    for (int pass = 0; pass < 2; pass++) {
        final_pass = pass == 1;
        long pc = 0;
        for (size_t n = 0; n < lines.size(); n++) {
            std::string ln = lines[n].substr(0, lines[n].find(';'));
            ln = trim(ln);
            if (ln.empty()) continue;
            std::smatch m;
            if (std::regex_match(ln, m, std::regex(R"((\w+):\s*(.*))"))) { syms[m[1]] = pc; ln = trim(m[2]); if (ln.empty()) continue; }
            if (std::regex_match(ln, m, std::regex(R"((\w+)\s*=\s*(\S+))"))) { syms[m[1]] = val(m[2]); continue; }
            size_t sp = ln.find_first_of(" \t");
            std::string mn = ln.substr(0, sp), arg = sp == std::string::npos ? "" : trim(ln.substr(sp));
            for (char& c : mn) c = char(tolower(c));
            if (mn == ".org") { pc = val(arg); continue; }
            if (mn == ".byte" || mn == ".word") {
                for (const std::string& v : split(arg)) {
                    long x = val(v);
                    out[pc++] = uint8_t(x);
                    if (mn == ".word") out[pc++] = uint8_t(x >> 8);
                }
                continue;
            }
            std::vector<std::string> ops = arg.empty() ? std::vector<std::string>{} : split(arg);
            std::vector<std::string> fs; std::vector<Val> vals;
            norm(ops, fs, vals);
            bool br = std::find(branches.begin(), branches.end(), mn) != branches.end();
            if (br) fs.back() = "r";
            std::string f;
            for (size_t i = 0; i < fs.size(); i++) f += (i ? "," : "") + fs[i];
            if (f.empty()) f = "-";
            if (mn == "pcall") f = "u";
            if (mn == "tset1" || mn == "tclr1") f = "!a";
            if (f == "d,d" && (mn == "or" || mn == "and" || mn == "eor" || mn == "cmp" || mn == "adc" || mn == "sbc" || mn == "mov")) f = "d,d2";
            auto it = enc.find(mn + " " + f);
            if (it == enc.end()) throw std::runtime_error("line " + std::to_string(n + 1) + ": cannot encode '" + ln + "' (" + f + ")");
            std::vector<uint8_t> b{uint8_t(it->second)};
            if (f == "d,d2") { long d = val(vals[0].text), s = val(vals[1].text); b.push_back(uint8_t(s)); b.push_back(uint8_t(d)); }
            else if (f == "d,#i") { long d = val(vals[0].text), i = val(vals[1].text); b.push_back(uint8_t(i)); b.push_back(uint8_t(d)); }
            else if (mn == "pcall") { b.push_back(uint8_t(val(ops[0]))); }
            else {
                if (br) vals.pop_back();
                for (const Val& v : vals) {
                    long x = val(v.text);
                    if (v.kind == 'm') { x = (x & 0x1FFF) | (long(v.bit) << 13); b.push_back(uint8_t(x)); b.push_back(uint8_t(x >> 8)); }
                    else if (v.kind == 'a') { b.push_back(uint8_t(x)); b.push_back(uint8_t(x >> 8)); }
                    else b.push_back(uint8_t(x));
                }
                if (br) {
                    long t = val(ops.back()), r = t - (pc + long(b.size()) + 1);
                    if (final_pass && (r < -128 || r > 127)) throw std::runtime_error("line " + std::to_string(n + 1) + ": branch out of range");
                    b.push_back(uint8_t(r));
                }
            }
            for (uint8_t x : b) out[pc++] = x;
        }
    }
    if (out.empty()) throw std::runtime_error("nothing assembled");
    long lo = out.begin()->first, hi = out.rbegin()->first;
    std::vector<uint8_t> bin(size_t(hi - lo + 1), 0);
    for (auto& [a, x] : out) bin[size_t(a - lo)] = x;
    std::ofstream o(argv[2], std::ios::binary);
    o.write((const char*)bin.data(), std::streamsize(bin.size()));
    return 0;
} catch (const std::exception& e) {
    fprintf(stderr, "spcasm: %s\n", e.what());
    return 1;
}
