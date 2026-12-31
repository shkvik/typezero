#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, parts;
    cin >> size >> parts;
    vector<int64_t> counts(parts);

    for (int64_t number = 1; number <= parts; number++) {
        counts[number * number % parts] += size / parts + (number <= size % parts ? 1 : 0);
    }

    int64_t pairs = 0;

    for (int64_t rest = 0; rest < parts; rest++) {
        pairs += counts[rest] * counts[(parts - rest) % parts];
    }

    cout << pairs << '\n';
}
