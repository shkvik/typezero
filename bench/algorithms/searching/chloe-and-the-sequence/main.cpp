#include "../../shared/shared.hpp"

using namespace std;

int64_t valueAt(int64_t place) {
    return place % 2 == 1 ? 1 : 1 + valueAt(place / 2);
}

int main() {
    int64_t steps, place;
    cin >> steps >> place;
    cout << valueAt(place) << '\n';
}
