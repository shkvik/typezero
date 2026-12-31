#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t points, area;
    cin >> points >> area;
    cout << (area + points - 1) / points << '\n';
}
