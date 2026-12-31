#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t red, green, blue;
    cin >> red >> green >> blue;
    int64_t all = red + green + blue;
    cout << min(all / 3, all - max({red, green, blue})) << '\n';
}
