#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t people, degree;
    cin >> people >> degree;
    // The ways to split so many things into so many parts.
    vector<int64_t> ways(degree + 1);
    ways[0] = 1;

    for (int64_t row = 1; row <= degree; row++) {
        for (int64_t parts = row; parts >= 1; parts--) {
            ways[parts] = (ways[parts] * parts + ways[parts - 1]) % modulo;
        }

        ways[0] = 0;
    }

    int64_t total = 0;
    int64_t falling = 1;

    for (int64_t parts = 1; parts <= min(people, degree); parts++) {
        falling = falling * (people - parts + 1) % modulo;
        total = (total + ways[parts] * falling % modulo * power(2, people - parts, modulo)) % modulo;
    }

    cout << total << '\n';
}
