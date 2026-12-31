#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t kids;
    cin >> kids;
    int64_t place = 0;

    for (int64_t step = 1; step < kids; step++) {
        place = (place + step) % kids;
        cout << place + 1 << ' ';
    }
}
