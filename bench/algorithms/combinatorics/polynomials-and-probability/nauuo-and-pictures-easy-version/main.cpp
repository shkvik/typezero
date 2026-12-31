#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, visits;
    cin >> size >> visits;
    vector<int64_t> likes = readInts(size);
    vector<int64_t> weights = readInts(size);
    array<int64_t, 2> sums = {};

    for (int64_t index = 0; index < size; index++) {
        sums[likes[index]] += weights[index];
    }

    auto [bad, good] = sums;
    // The chances of each number of good pictures among the visits.
    vector<int64_t> chances = {1};

    for (int64_t visit = 0; visit < visits; visit++) {
        vector<int64_t> later(visit + 2);

        for (int64_t added = 0; added <= visit; added++) {
            int64_t first = good + added;
            int64_t second = bad - (visit - added);

            if (second < 0) {
                continue;
            }

            int64_t own = chances[added] * power(first + second, modulo - 2, modulo) % modulo;
            later[added + 1] = (later[added + 1] + own * first) % modulo;
            later[added] = (later[added] + own * second) % modulo;
        }

        chances = later;
    }

    int64_t goodAfter = 0;
    int64_t badAfter = 0;

    for (int64_t added = 0; added <= visits; added++) {
        goodAfter = (goodAfter + chances[added] * (good + added)) % modulo;
        badAfter = (badAfter + chances[added] * max<int64_t>(0, bad - (visits - added))) % modulo;
    }

    int64_t goodShare = goodAfter * power(good, modulo - 2, modulo) % modulo;
    int64_t badShare = badAfter * power(bad, modulo - 2, modulo) % modulo;

    for (int64_t index = 0; index < size; index++) {
        cout << weights[index] * (likes[index] == 1 ? goodShare : badShare) % modulo << '\n';
    }
}
