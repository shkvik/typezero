#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t plates, first, second;
    cin >> plates >> first >> second;
    int64_t best = 0;

    for (int64_t pieces = 1; pieces <= min(first, second); pieces++) {
        if (first / pieces + second / pieces >= plates) {
            best = pieces;
        }
    }

    cout << best << '\n';
}
