#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    char column, row;
    cin >> column >> row;
    int64_t columns = column == 'a' || column == 'h' ? 2 : 3;
    int64_t rows = row == '1' || row == '8' ? 2 : 3;
    cout << columns * rows - 1 << '\n';
}
