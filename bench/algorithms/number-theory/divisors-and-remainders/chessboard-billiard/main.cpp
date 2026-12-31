#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    cout << gcd(rows - 1, columns - 1) + 1 << '\n';
}
