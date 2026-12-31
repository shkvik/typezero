#include "../../../shared/shared.hpp"

using namespace std;

int64_t largest(int64_t most) {
    if (most <= 2) {
        return most;
    }
    if (most % 2 == 1) {
        return most * (most - 1) * (most - 2);
    }

    return most % 3 != 0 ? most * (most - 1) * (most - 3) : (most - 1) * (most - 2) * (most - 3);
}

int main() {
    int64_t most;
    cin >> most;
    cout << largest(most) << '\n';
}
