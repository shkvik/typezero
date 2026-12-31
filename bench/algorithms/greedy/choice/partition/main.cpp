#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t sum = 0;

    for (int64_t own : readInts(size)) {
        sum += abs(own);
    }

    cout << sum << '\n';
}
