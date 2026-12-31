#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, place;
    cin >> size >> place;
    vector<pair<int64_t, int64_t>> teams(size);

    for (auto& [solved, penalty] : teams) {
        cin >> solved >> penalty;
        solved = -solved;
    }

    sort(teams.begin(), teams.end());
    cout << ranges::count(teams, teams[place - 1]) << '\n';
}
