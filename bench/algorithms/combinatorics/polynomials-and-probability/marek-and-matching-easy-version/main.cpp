#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    int64_t share = power(100, modulo - 2, modulo);
    int64_t masks = 1 << size;
    // For each place the sets that do not have it and are not whole with it.
    vector<uint64_t> without(size);

    for (int64_t own = 0; own < masks - 1; own++) {
        for (int64_t place = 0; place < size; place++) {
            if ((own >> place & 1) == 0 && (own | 1 << place) != masks - 1) {
                without[place] |= uint64_t(1) << own;
            }
        }
    }

    unordered_map<uint64_t, int64_t> states = {{1, 1}};
    int64_t answer = 0;

    for (int64_t row = 0; row < size; row++) {
        vector<int64_t> chances = readInts(size);
        unordered_map<uint64_t, int64_t> later;

        for (const auto& [state, chance] : states) {
            for (int64_t edges = 0; edges < masks; edges++) {
                int64_t own = chance;
                uint64_t goal = 0;
                bool isWhole = false;

                for (int64_t place = 0; place < size; place++) {
                    if ((edges >> place & 1) == 0) {
                        own = own * ((100 - chances[place]) * share % modulo) % modulo;
                        continue;
                    }

                    own = own * (chances[place] * share % modulo) % modulo;
                    goal |= (state & without[place]) << (1 << place);
                    isWhole = isWhole || (state >> (masks - 1 - (1 << place)) & 1) == 1;
                }
                if (row == size - 1) {
                    answer = (answer + (isWhole ? own : 0)) % modulo;
                } else if (own != 0 && goal != 0) {
                    later[goal] = (later[goal] + own) % modulo;
                }
            }
        }

        states = later;
    }

    cout << answer << '\n';
}
