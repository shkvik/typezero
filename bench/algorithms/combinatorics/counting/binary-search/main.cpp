#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, value, place;
    cin >> size >> value >> place;
    int64_t smaller = value - 1;
    int64_t larger = size - value;
    int64_t ways = 1;
    int64_t low = 0;
    int64_t high = size;

    while (low < high) {
        int64_t middle = (low + high) / 2;

        if (middle > place) {
            ways = ways * max<int64_t>(0, larger--) % modulo;
            high = middle;
            continue;
        }
        if (middle < place) {
            ways = ways * max<int64_t>(0, smaller--) % modulo;
        }

        low = middle + 1;
    }

    for (int64_t factor = 1; factor <= smaller + larger; factor++) {
        ways = ways * factor % modulo;
    }

    cout << ways << '\n';
}
