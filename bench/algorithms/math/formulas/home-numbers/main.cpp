#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t houses, house;
    cin >> houses >> house;
    cout << (house % 2 == 1 ? (house + 1) / 2 : (houses - house) / 2 + 1) << '\n';
}
