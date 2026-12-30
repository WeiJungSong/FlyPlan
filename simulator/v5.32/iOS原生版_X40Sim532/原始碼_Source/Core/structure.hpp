// Strength monitor of the printed thin shell.  The air load of every wing strip, the wheel loads and the thrust of the flight model are put on the stresses of the
// shell model (0.38 / 0.45 mm walls with ribs, inertia relief included), which were computed once per unit load; index 1 = typical strength of the printed wall reached on 0.2 cm2.
// Skins that bulge under suction carry less than the linear model says: factors by wing load from the large-deflection runs (struct.json).
// The skin around the elevon servo bay (loc) is bent locally by the servo load and turns into a membrane: there the large-deflection run gives half of the linear index at full elevon, 42.5 m/s; index = lk * linear^lp.
#pragma once
#include "plant.hpp"
namespace x40 {
struct Structure {
    static constexpr int MP = 24; int np = 0, ne = 0, nl = 0; bool ok = false; std::vector<std::string> id, name; std::vector<int> pla; std::vector<double> cutx; std::vector<std::vector<double>> box;      // parts of one half (centre parts count for both sides); cutx: where the wing comes off when this part gives way, m from the centre line
    double lim = 1, lim_break = 1.25, geq = 0, kT = 1; float skin[2][MP] = {{0}}, rib[2][MP] = {{0}}, peak[2][MP] = {{0}}, peak_rib[2][MP] = {{0}}; double peak_t = 0, peak_g = 0; float top = 0, top_rib = 0, ptop = 0, ptop_rib = 0; int top_part = -1, top_side = 0, peak_part = -1, peak_side = 0;
    bool load(const std::string &dir); void reset(); void eval(const Aircraft &A, const Plant &P, double q, double temp, double t);
    float val(int s, int p) const { return std::max(skin[s][p], rib[s][p]); } float pk(int s, int p) const { return std::max(peak[s][p], peak_rib[s][p]); }
private:
    struct El { float area, a, c, s; int flat; bool loc = false; int part = 0; }; double lk = .468, lp = 2/3.; struct Grp { int part, rib, i0, n; }; std::vector<El> el; std::vector<Grp> grp; std::vector<float> C, S, An, ix; std::vector<int> anti; std::vector<double> gg; std::vector<std::vector<double>> amp, rec; std::vector<double> ampr, recr; double L4 = 0, Ld = 1, MB1 = 1, kup = .285, krib = 0, ymom[12] = {0};
};
}
