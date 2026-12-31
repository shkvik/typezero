#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    int64_t share = power(100, modulo - 2, modulo);
    vector<int64_t> places;
    vector<vector<int64_t>> groups(size + 1);

    for (int64_t own = 0; own < 1 << size; own++) {
        vector<int64_t>& group = groups[popcount(uint64_t(own))];
        places.push_back(group.size());
        group.push_back(own);
    }

    // A state is a set of the sets of columns that can be matched, all of one size.
    unordered_map<int64_t, int64_t> states = {{1, 1}};

    for (int64_t row = 0; row < size; row++) {
        vector<int64_t> weights = {1};

        for (int64_t percent : readInts(size)) {
            int64_t taken = percent * share % modulo;
            int64_t other = (100 - percent) * share % modulo;
            size_t known = weights.size();

            for (size_t index = 0; index < known; index++) {
                weights.push_back(weights[index] * taken % modulo);
                weights[index] = weights[index] * other % modulo;
            }
        }

        unordered_map<int64_t, int64_t> later;

        for (const auto& [state, chance] : states) {
            vector<int64_t> goals = {0};

            for (int64_t place = 0; place < size; place++) {
                int64_t moved = 0;

                for (size_t index = 0; index < groups[row].size(); index++) {
                    int64_t own = groups[row][index];

                    if ((state >> index & 1) == 1 && (own >> place & 1) == 0) {
                        moved |= int64_t(1) << places[own | 1 << place];
                    }
                }

                size_t known = goals.size();

                for (size_t index = 0; index < known; index++) {
                    goals.push_back(goals[index] | moved);
                }
            }

            for (size_t edges = 0; edges < goals.size(); edges++) {
                int64_t own = chance * weights[edges] % modulo;

                if (own != 0 && goals[edges] != 0) {
                    int64_t& cell = later[goals[edges]];
                    cell = (cell + own) % modulo;
                }
            }
        }

        states = later;
    }

    cout << states[1] << '\n';
}
