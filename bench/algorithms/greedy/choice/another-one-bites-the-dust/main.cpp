#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, both;
    cin >> a >> b >> both;
    int64_t single = a == b ? 2 * a : 2 * min(a, b) + 1;
    cout << single + 2 * both << '\n';
}
