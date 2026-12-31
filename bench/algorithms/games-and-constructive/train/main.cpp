#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t farAway = 1'000'000;

int main() {
    int64_t wagons, start, controller;
    string to, direction, states;
    cin >> wagons >> start >> controller >> to >> direction >> states;
    int64_t step = direction == "head" ? -1 : 1;
    int64_t last = states.size();
    vector<int64_t> places = {controller};

    for (int64_t minute = 0; minute < last; minute++) {
        places.push_back(places.back() + step);

        if (places.back() == 1 || places.back() == wagons) {
            step = -step;
        }
    }

    // The latest minute when the stowaway from each wagon is caught.
    vector<int64_t> latest(wagons + 1, farAway);

    for (int64_t minute = last - 1; minute >= 0; minute--) {
        int64_t before = places[minute];
        int64_t after = places[minute + 1];
        bool isStop = states[minute] == '1';
        vector<int64_t> later(wagons + 1);

        for (int64_t own = 1; own <= wagons; own++) {
            int64_t best = isStop && minute == last - 1 ? farAway : 0;

            for (int64_t goal = 1; goal <= wagons; goal++) {
                if (isStop && goal != after) {
                    best = max(best, latest[goal]);
                } else if (!isStop && abs(goal - own) <= 1) {
                    best = max(best, goal == before || goal == after ? minute + 1 : latest[goal]);
                }
            }

            later[own] = best;
        }

        latest = later;
    }
    if (latest[start] == farAway) {
        cout << "Stowaway\n";
    } else {
        cout << "Controller " << latest[start] << '\n';
    }
}
