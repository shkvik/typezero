#include "../../../shared/shared.hpp"

using namespace std;

using Used = array<size_t, 3>;

struct Word {
    // The places of the letters V, K and all the others.
    array<vector<int64_t>, 3> kinds;
    map<pair<Used, bool>, int64_t> known;

    // The letters that a letter has to pass to come right after the used ones.
    int64_t movesTo(const Used& used, int kind) const {
        int64_t place = kinds[kind][used[kind]];
        int64_t moves = 0;

        for (int other = 0; other < 3; other++) {
            for (size_t index = used[other]; index < kinds[other].size(); index++) {
                moves += kinds[other][index] < place ? 1 : 0;
            }
        }

        return moves;
    }

    int64_t cheapest(const Used& used, bool isAfterV) {
        if (used == Used{kinds[0].size(), kinds[1].size(), kinds[2].size()}) {
            return 0;
        }

        auto ready = known.find({used, isAfterV});

        if (ready != known.end()) {
            return ready->second;
        }

        int64_t best = 1'000'000;

        for (int kind = 0; kind < 3; kind++) {
            if (used[kind] == kinds[kind].size() || (kind == 1 && isAfterV)) {
                continue;
            }

            Used later = used;
            later[kind]++;
            best = min(best, movesTo(used, kind) + cheapest(later, kind == 0));
        }

        return known[{used, isAfterV}] = best;
    }
};

int main() {
    int64_t size;
    string letters;
    cin >> size >> letters;
    Word word;

    for (int64_t index = 0; index < size; index++) {
        word.kinds[letters[index] == 'V' ? 0 : letters[index] == 'K' ? 1 : 2].push_back(index);
    }

    cout << word.cheapest({}, false) << '\n';
}
