#include "../../shared/shared.hpp"

using namespace std;

vector<int64_t> sumsOf(const vector<int64_t>& list, int64_t from, int64_t to, int64_t modulo) {
    vector<int64_t> sums = {0};

    for (int64_t place = from; place < to; place++) {
        size_t known = sums.size();

        for (size_t index = 0; index < known; index++) {
            sums.push_back((sums[index] + list[place]) % modulo);
        }
    }

    sort(sums.begin(), sums.end());

    return sums;
}

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    vector<int64_t> numbers = readInts(size);
    vector<int64_t> first = sumsOf(numbers, 0, size / 2, modulo);
    vector<int64_t> second = sumsOf(numbers, size / 2, size, modulo);
    size_t place = second.size() - 1;
    int64_t best = first.back() + second.back() - modulo;

    for (int64_t own : first) {
        while (place > 0 && own + second[place] >= modulo) {
            place--;
        }
        if (own + second[place] < modulo) {
            best = max(best, own + second[place]);
        }
    }

    cout << best << '\n';
}
