#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t coins = sumOf(readInts(5));
    cout << (coins > 0 && coins % 5 == 0 ? coins / 5 : -1) << '\n';
}
