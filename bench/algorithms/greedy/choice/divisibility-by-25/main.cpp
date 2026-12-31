#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t never = INT64_MAX;

int64_t movesFor(string digits, const string& ending) {
    int64_t moves = 0;

    for (int index = 1; index >= 0; index--) {
        int64_t place = ssize(digits) - 2 + index;
        size_t from = place < 0 ? string::npos : digits.rfind(ending[index], place);

        if (from == string::npos) {
            return never;
        }

        digits.erase(from, 1);
        digits.insert(place, 1, ending[index]);
        moves += place - from;
    }

    size_t lead = digits.find_first_not_of('0');

    if (lead == string::npos) {
        return never;
    }

    char first = digits[lead];
    digits.erase(lead, 1);
    digits.insert(0, 1, first);

    return digits.ends_with(ending) ? moves + lead : never;
}

int main() {
    string text;
    cin >> text;
    int64_t best = never;

    for (string ending : {"00", "25", "50", "75"}) {
        best = min(best, movesFor(text, ending));
    }

    cout << (best == never ? -1 : best) << '\n';
}
