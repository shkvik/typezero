#include "../../../shared/shared.hpp"

using namespace std;

// The arrays with the given smallest number, over the factorial of their size.
int64_t countWith(int64_t size, int64_t smallest, const vector<int64_t>& inverses, int64_t modulo) {
    vector<vector<int64_t>> ways(size + 1, vector<int64_t>(smallest + 1));

    for (int64_t taken = 1; taken <= min(size, smallest); taken++) {
        ways[taken][0] = inverses[taken];
    }

    for (int64_t value = smallest + 1; value <= size + 1; value++) {
        int64_t extra = value - smallest;
        vector<vector<int64_t>> later = ways;

        for (int64_t known = 1; known <= size; known++) {
            for (int64_t sum = 0; sum <= smallest; sum++) {
                int64_t way = ways[known][sum];

                if (way == 0) {
                    continue;
                }

                for (int64_t taken = 1; known + taken <= size; taken++) {
                    int64_t total = sum + taken * extra;
                    int64_t all = known + taken;

                    if (total > smallest || total > smallest * (value - all)) {
                        break;
                    }

                    later[all][total] = (later[all][total] + way * inverses[taken]) % modulo;
                }
            }
        }

        ways = later;
    }

    return sumOf(ways[size]) % modulo;
}

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    vector<int64_t> inverses = {1};

    for (int64_t index = 1; index <= size; index++) {
        inverses.push_back(inverses.back() * power(index, modulo - 2, modulo) % modulo);
    }

    int64_t total = 0;

    for (int64_t smallest = 1; smallest <= size; smallest++) {
        int64_t rest = size - smallest;

        if (rest * (rest + 1) / 2 <= smallest) {
            total += countWith(size, smallest, inverses, modulo);
        }
    }

    for (int64_t index = 1; index <= size; index++) {
        total = total * index % modulo;
    }

    cout << (total + 1) % modulo << '\n';
}
