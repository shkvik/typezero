#include "../../../shared/shared.hpp"

using namespace std;

int64_t ties(int64_t most, int64_t first, int64_t second) {
    int64_t least = min(first, second);
    int64_t part = first / gcd(first, second);

    if (part > most / second) {
        return min(most, least - 1);
    }

    int64_t cycle = part * second;

    return most / cycle * least + min(least, most % cycle + 1) - 1;
}

int main() {
    int64_t most, first, second;
    cin >> most >> first >> second;
    int64_t count = ties(most, first, second);
    int64_t divisor = gcd(count, most);
    cout << count / divisor << '/' << most / divisor << '\n';
}
