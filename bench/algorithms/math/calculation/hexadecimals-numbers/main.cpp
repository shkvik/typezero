#include "../../../shared/shared.hpp"

using namespace std;

int64_t countFrom(int64_t value, int64_t most) {
    return value > most ? 0 : 1 + countFrom(value * 10, most) + countFrom(value * 10 + 1, most);
}

int main() {
    int64_t most;
    cin >> most;
    cout << countFrom(1, most) << '\n';
}
