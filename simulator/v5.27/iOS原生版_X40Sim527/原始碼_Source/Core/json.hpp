// Minimal JSON reader for the aircraft and field packages (numbers, strings, arrays, objects).
#pragma once
#include <string>
#include <vector>
#include <map>
#include <cstdlib>
#include <cstdio>
#include <cmath>
namespace x40 {
struct Json {
    enum T { Null, Num, Str, Arr, Obj, Bool } t = Null; double n = 0; std::string s; std::vector<Json> a; std::map<std::string, Json> o;
    const Json &operator[](const char *k) const { static const Json z; auto i = o.find(k); return i == o.end() ? z : i->second; }
    const Json &operator[](int i) const { return (*this)[(size_t)i]; }
    const Json &operator[](size_t i) const { static const Json z; return i < a.size() ? a[i] : z; }
    bool has(const char *k) const { return o.count(k) > 0; }
    double num(double d = 0) const { return t == Num || t == Bool ? n : d; }
    std::string str(const char *d = "") const { return t == Str ? s : std::string(d); }
    std::vector<double> vec() const { std::vector<double> v; flat(v); return v; }
    void flat(std::vector<double> &v) const { if (t == Num) v.push_back(n); else for (auto &x : a) x.flat(v); }
    size_t size() const { return a.size(); }
    static bool parse(const std::string &x, Json &out, std::string &err) { size_t i = 0; if (!val(x, i, out, err)) { err += " at byte " + std::to_string(i); return false; } return true; }
    static bool load(const std::string &path, Json &out, std::string &err) { FILE *f = fopen(path.c_str(), "rb"); if (!f) { err = "cannot open " + path; return false; } std::string s; char b[65536]; size_t n; while ((n = fread(b, 1, sizeof b, f)) > 0) s.append(b, n); fclose(f); return parse(s, out, err); }
private:
    static void ws(const std::string &x, size_t &i) { while (i < x.size() && (x[i] == ' ' || x[i] == '\n' || x[i] == '\r' || x[i] == '\t')) i++; }
    static void utf8(std::string &s, unsigned c) { if (c < 0x80) s += char(c); else if (c < 0x800) { s += char(0xC0 | c >> 6); s += char(0x80 | (c & 63)); } else if (c < 0x10000) { s += char(0xE0 | c >> 12); s += char(0x80 | (c >> 6 & 63)); s += char(0x80 | (c & 63)); } else { s += char(0xF0 | c >> 18); s += char(0x80 | (c >> 12 & 63)); s += char(0x80 | (c >> 6 & 63)); s += char(0x80 | (c & 63)); } }
    static bool strv(const std::string &x, size_t &i, std::string &s, std::string &e) {
        if (x[i] != '"') { e = "string expected"; return false; } i++;
        while (i < x.size() && x[i] != '"') { if (x[i] == '\\') { i++; if (i >= x.size()) break; char c = x[i++]; switch (c) { case 'n': s += '\n'; break; case 't': s += '\t'; break; case 'r': s += '\r'; break; case 'b': s += '\b'; break; case 'f': s += '\f'; break;
            case 'u': { unsigned u = strtoul(x.substr(i, 4).c_str(), nullptr, 16); i += 4; if (u >= 0xD800 && u < 0xDC00 && x.compare(i, 2, "\\u") == 0) { unsigned l = strtoul(x.substr(i + 2, 4).c_str(), nullptr, 16); i += 6; u = 0x10000 + ((u - 0xD800) << 10) + (l - 0xDC00); } utf8(s, u); break; } default: s += c; } } else s += x[i++]; }
        if (i >= x.size()) { e = "unterminated string"; return false; } i++; return true; }
    static bool val(const std::string &x, size_t &i, Json &v, std::string &e) {
        ws(x, i); if (i >= x.size()) { e = "unexpected end"; return false; } char c = x[i];
        if (c == '{') { v.t = Obj; i++; ws(x, i); if (x[i] == '}') { i++; return true; } for (;;) { ws(x, i); std::string k; if (!strv(x, i, k, e)) return false; ws(x, i); if (x[i] != ':') { e = "':' expected"; return false; } i++; if (!val(x, i, v.o[k], e)) return false; ws(x, i); if (x[i] == ',') { i++; continue; } if (x[i] == '}') { i++; return true; } e = "',' or '}' expected"; return false; } }
        if (c == '[') { v.t = Arr; i++; ws(x, i); if (x[i] == ']') { i++; return true; } for (;;) { v.a.emplace_back(); if (!val(x, i, v.a.back(), e)) return false; ws(x, i); if (x[i] == ',') { i++; continue; } if (x[i] == ']') { i++; return true; } e = "',' or ']' expected"; return false; } }
        if (c == '"') { v.t = Str; return strv(x, i, v.s, e); }
        if (!x.compare(i, 4, "true")) { v.t = Bool; v.n = 1; i += 4; return true; } if (!x.compare(i, 5, "false")) { v.t = Bool; v.n = 0; i += 5; return true; } if (!x.compare(i, 4, "null")) { i += 4; return true; }
        const char *b = x.c_str() + i; char *q; v.n = strtod(b, &q); if (q == b) { e = "value expected"; return false; } v.t = Num; i += q - b; return true; }
};
}
