#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, x, y;
    cin >> size >> x >> y;
    cout << (max(x, y) - 1 <= size - min(x, y) ? "White" : "Black") << '\n';
}
