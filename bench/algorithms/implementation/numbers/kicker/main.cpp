#include "../../../shared/shared.hpp"

using namespace std;

struct Team {
    int64_t defence;
    int64_t attack;

    bool beats(const Team& other) const {
        return defence > other.attack && attack > other.defence;
    }
};

array<Team, 2> readTeams() {
    Team one, other;
    cin >> one.defence >> other.attack >> other.defence >> one.attack;

    return {one, other};
}

int main() {
    auto [a, b] = readTeams();
    auto [c, d] = readTeams();
    bool isFirst = (a.beats(c) && a.beats(d)) || (b.beats(c) && b.beats(d));
    bool isSecond = (c.beats(a) || d.beats(a)) && (c.beats(b) || d.beats(b));
    cout << (isFirst ? "Team 1" : isSecond ? "Team 2" : "Draw") << '\n';
}
