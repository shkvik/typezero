#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t now, following, index;
    cin >> now >> following >> index;

    for (int64_t step = 0; step < index; step++) {
        now = exchange(following, now + following);
    }

    cout << now << '\n';
}
