#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t red, blue;
    cin >> red >> blue;
    cout << max(red, blue) - 1 << ' ' << min(red, blue) << '\n';
}
