#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t mounds;
    cin >> mounds;

    for (int64_t step = 0; step < mounds; step++) {
        cout << (step % 2 == 0 ? step / 2 + 1 : mounds - step / 2) << ' ';
    }
}
