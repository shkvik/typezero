#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cities, tank;
    cin >> cities >> tank;
    int64_t price = min(tank, cities - 1);

    for (int64_t city = 2; city <= cities - tank; city++) {
        price += city;
    }

    cout << price << '\n';
}
