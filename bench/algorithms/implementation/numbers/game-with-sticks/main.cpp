#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    cout << (min(rows, columns) % 2 == 1 ? "Akshat" : "Malvika") << '\n';
}
