#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    int64_t last = -1'000'000;

    for (int64_t scooter = 1; scooter <= count; scooter++) {
        int64_t place;
        cin >> place;
        last = max(place - scooter, last + 1);
        cout << last << '\n';
    }
}
