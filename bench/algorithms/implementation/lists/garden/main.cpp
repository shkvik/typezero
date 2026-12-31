#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, length;
    cin >> size >> length;
    int64_t best = length;

    for (int64_t bucket : readInts(size)) {
        if (length % bucket == 0) {
            best = min(best, length / bucket);
        }
    }

    cout << best << '\n';
}
