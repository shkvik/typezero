#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, low, high;
    cin >> size >> low >> high;
    array<int64_t, 3> ways = {1, 0, 0};

    for (int64_t place = 0; place < size; place++) {
        array<int64_t, 3> later = {};

        for (int sum = 0; sum < 3; sum++) {
            for (int rest = 0; rest < 3; rest++) {
                int64_t numbers = (high + 3 - rest) / 3 - (low + 2 - rest) / 3;
                later[(sum + rest) % 3] = (later[(sum + rest) % 3] + numbers * ways[sum]) % modulo;
            }
        }

        ways = later;
    }

    cout << ways[0] << '\n';
}
