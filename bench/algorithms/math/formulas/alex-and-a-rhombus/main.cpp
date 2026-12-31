#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t order;
    cin >> order;
    cout << 2 * order * (order - 1) + 1 << '\n';
}
