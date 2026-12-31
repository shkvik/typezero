#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;
constexpr size_t most = 10;

int main() {
    int64_t length, size;
    cin >> length >> size;
    vector<string> words = readList<string>(size);
    set<string> known = {""};

    for (const string& word : words) {
        for (size_t taken = 1; taken <= word.size(); taken++) {
            known.insert(word.substr(0, taken));
        }
    }

    vector<string> prefixes(known.begin(), known.end());
    vector<array<size_t, 4>> goals(prefixes.size());
    vector<size_t> covers(prefixes.size());

    for (size_t node = 0; node < prefixes.size(); node++) {
        for (size_t letter = 0; letter < 4; letter++) {
            // The longest known end of the text.
            string text = prefixes[node] + "ACGT"[letter];

            while (!known.contains(text)) {
                text.erase(0, 1);
            }

            goals[node][letter] = lower_bound(prefixes.begin(), prefixes.end(), text) - prefixes.begin();
        }

        for (const string& word : words) {
            if (prefixes[node].ends_with(word)) {
                covers[node] = max(covers[node], word.size());
            }
        }
    }

    // The ways by the known end and the number of the last letters that are not covered yet.
    vector<array<int64_t, most + 1>> ways(prefixes.size());
    ways[0][0] = 1;

    for (int64_t place = 0; place < length; place++) {
        vector<array<int64_t, most + 1>> later(prefixes.size());

        for (size_t node = 0; node < prefixes.size(); node++) {
            for (size_t open = 0; open <= most; open++) {
                int64_t own = ways[node][open] % modulo;

                if (own == 0) {
                    continue;
                }

                for (size_t goal : goals[node]) {
                    if (covers[goal] > open) {
                        later[goal][0] += own;
                    } else if (open < most) {
                        later[goal][open + 1] += own;
                    }
                }
            }
        }

        ways = later;
    }

    int64_t total = 0;

    for (const array<int64_t, most + 1>& row : ways) {
        total += row[0] % modulo;
    }

    cout << total % modulo << '\n';
}
