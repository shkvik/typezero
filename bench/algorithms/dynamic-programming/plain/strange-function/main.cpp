#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t partitions(int64_t size, bool isTriangular) {
    vector<int64_t> ways(size + 1);
    ways[0] = 1;

    for (int64_t index = 1; index <= size; index++) {
        int64_t part = isTriangular ? index * (index + 1) / 2 : index;

        for (int64_t sum = part; sum <= size; sum++) {
            ways[sum] = (ways[sum] + ways[sum - part]) % modulo;
        }
    }

    return (sumOf(ways) - 1) % modulo;
}

struct Search {
    int64_t size;
    int64_t times;

    // If the shortest sequence that ends with these counts is short enough.
    bool isPossible(vector<int64_t> list) const {
        for (int64_t step = 1; step < times; step++) {
            vector<int64_t> longer;
            int64_t sum = 0;

            for (size_t index = 0; index < list.size(); index++) {
                sum += int64_t(index + 1) * list[index];

                if (sum > size) {
                    return false;
                }

                longer.insert(longer.end(), list[index], index + 1);
            }
            if (longer.size() == 1) {
                return true;
            }

            ranges::reverse(longer);
            list = longer;
        }

        return sumOf(list) <= size;
    }

    int64_t found(vector<int64_t>& counts) const {
        int64_t last = counts.empty() ? INT64_MAX : counts.back();
        int64_t sequences = 0;

        for (int64_t own = 1; own <= last; own++) {
            counts.push_back(own);
            bool isGood = isPossible(counts);

            if (isGood) {
                sequences += 1 + found(counts);
            }

            counts.pop_back();

            if (!isGood) {
                break;
            }
        }

        return sequences;
    }
};

int main() {
    int64_t size, times;
    cin >> size >> times;
    vector<int64_t> counts;
    cout << (times <= 2 ? partitions(size, times == 2) : Search{size, times}.found(counts) % modulo) << '\n';
}
