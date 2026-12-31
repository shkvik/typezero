#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t score;
    cin >> score;
    bool isPossible = false;

    for (int64_t houses = 0; houses <= score; houses += 1'234'567) {
        for (int64_t cars = houses; cars <= score; cars += 123'456) {
            isPossible |= (score - cars) % 1234 == 0;
        }
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
