#include "../../shared/shared.hpp"

using namespace std;

const string own = "BERLAND";

struct Team {
    int64_t games = 0;
    int64_t points = 0;
    int64_t difference = 0;
    int64_t scored = 0;

    void play(int64_t goals, int64_t missed) {
        games++;
        points += goals > missed ? 3 : goals == missed ? 1 : 0;
        difference += goals - missed;
        scored += goals;
    }
};

bool isEnough(map<string, Team> teams, const string& rival, int64_t scored, int64_t missed) {
    teams[own].play(scored, missed);
    teams[rival].play(missed, scored);
    vector<tuple<int64_t, int64_t, int64_t, string>> results;

    for (const auto& [name, team] : teams) {
        results.emplace_back(-team.points, -team.difference, -team.scored, name);
    }

    sort(results.begin(), results.end());

    return get<3>(results[0]) == own || get<3>(results[1]) == own;
}

int main() {
    map<string, Team> teams;

    for (int game = 0; game < 5; game++) {
        string first, second;
        int64_t one, other;
        char colon;
        cin >> first >> second >> one >> colon >> other;
        teams[first].play(one, other);
        teams[second].play(other, one);
    }

    string rival;

    for (const auto& [name, team] : teams) {
        if (team.games == 2 && name != own) {
            rival = name;
        }
    }

    for (int64_t difference = 1; difference <= 60; difference++) {
        for (int64_t missed = 0; missed <= 60; missed++) {
            if (isEnough(teams, rival, missed + difference, missed)) {
                cout << missed + difference << ':' << missed << '\n';

                return 0;
            }
        }
    }

    cout << "IMPOSSIBLE\n";
}
