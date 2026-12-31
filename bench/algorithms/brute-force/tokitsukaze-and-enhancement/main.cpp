#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t health;
    cin >> health;
    cout << array{"1 A", "0 A", "1 B", "2 A"}[health % 4] << '\n';
}
