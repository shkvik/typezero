#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t row;
    char seat;
    cin >> row >> seat;
    row--;
    cout << row / 4 * 16 + row % 2 * 7 + int64_t(string("fedabc").find(seat)) + 1 << '\n';
}
