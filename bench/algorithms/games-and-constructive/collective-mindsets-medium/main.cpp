#include "../../shared/shared.hpp"

using namespace std;

int main() {
    uint64_t people;
    cin >> people;
    cout << (people - (people % 2 == 0 ? bit_floor(people) : 1)) / 2 << '\n';
}
