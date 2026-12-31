#include "../../../shared/shared.hpp"

using namespace std;

// All the sums and products are taken modulo 2^64.
using Word = uint64_t;

struct Splits {
    size_t men;
    // For each length of a line and each set of men the lines of men who know their neighbours, inside of the
    // set.
    vector<vector<Word>> groups;
    map<vector<size_t>, Word> totals = {};

    // Goes over all the ways to split the men into lines, the lengths in order.
    void split(vector<size_t> parts, const vector<Word>& product, size_t rest, size_t least) {
        Word sum = 0;

        for (size_t mask = 0; mask < product.size(); mask++) {
            Word value = product[mask] * groups[rest][mask];
            sum += (men - popcount(mask)) % 2 == 0 ? value : -value;
        }

        parts.push_back(rest);
        totals[parts] = sum;

        for (size_t part = least; 2 * part <= rest; part++) {
            vector<Word> smaller(product.size());

            for (size_t mask = 0; mask < product.size(); mask++) {
                smaller[mask] = product[mask] * groups[part][mask];
            }

            parts.back() = part;
            split(parts, smaller, rest - part, part);
        }
    }
};

vector<vector<Word>> groupsOf(const vector<size_t>& knows) {
    size_t men = knows.size();
    size_t all = size_t(1) << men;
    vector<Word> paths(all * men);
    vector<vector<Word>> groups(men + 1, vector<Word>(all));

    for (size_t man = 0; man < men; man++) {
        paths[(size_t(1) << man) * men + man] = 1;
    }

    for (size_t mask = 1; mask < all; mask++) {
        for (size_t last = 0; last < men; last++) {
            Word lines = paths[mask * men + last];

            if (lines == 0) {
                continue;
            }

            groups[popcount(mask)][mask] += lines;

            for (size_t rest = knows[last] & ~mask; rest > 0; rest &= rest - 1) {
                size_t man = countr_zero(rest);
                paths[(mask | size_t(1) << man) * men + man] += lines;
            }
        }
    }

    for (vector<Word>& group : groups) {
        for (size_t bit = 1; bit < all; bit *= 2) {
            for (size_t mask = 0; mask < all; mask++) {
                group[mask] += (mask & bit) != 0 ? group[mask ^ bit] : 0;
            }
        }
    }

    return groups;
}

int main() {
    size_t men;
    cin >> men;
    vector<size_t> knows;

    for (const string& line : readList<string>(men)) {
        size_t mask = 0;

        for (size_t index = 0; index < men; index++) {
            mask |= size_t(line[index] == '1' ? 1 : 0) << index;
        }

        knows.push_back(mask);
    }

    Splits splits = {men, groupsOf(knows)};
    splits.split({}, vector<Word>(size_t(1) << men, 1), men, 1);
    // The lines where the neighbours of the ones know each other, the others may too.
    vector<Word> answers;

    for (size_t code = 0; code < size_t(1) << (men - 1); code++) {
        vector<size_t> parts = {1};

        for (size_t place = 0; place < men - 1; place++) {
            if ((code >> place & 1) == 1) {
                parts.back()++;
            } else {
                parts.push_back(1);
            }
        }

        ranges::sort(parts);
        answers.push_back(splits.totals[parts]);
    }

    for (size_t bit = 1; bit < answers.size(); bit *= 2) {
        for (size_t code = 0; code < answers.size(); code++) {
            answers[code] -= (code & bit) == 0 ? answers[code | bit] : 0;
        }
    }

    for (Word answer : answers) {
        cout << answer << ' ';
    }
}
