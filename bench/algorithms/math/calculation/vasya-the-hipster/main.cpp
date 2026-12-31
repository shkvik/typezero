#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t red, blue;
    cin >> red >> blue;
    cout << min(red, blue) << ' ' << abs(red - blue) / 2 << '\n';
}
