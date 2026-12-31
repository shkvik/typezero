#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    cout << (columns == 1 ? rows - 1 : rows * (columns - 1)) << '\n';
}
