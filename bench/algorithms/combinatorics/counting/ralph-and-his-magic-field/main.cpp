#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t rows, columns, product;
    cin >> rows >> columns >> product;
    bool isPossible = product == 1 || rows % 2 == columns % 2;
    cout << (isPossible ? power(power(2, rows - 1, modulo), columns - 1, modulo) : 0) << '\n';
}
