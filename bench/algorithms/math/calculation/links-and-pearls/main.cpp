#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string necklace;
    cin >> necklace;
    int64_t pearls = ranges::count(necklace, 'o');
    int64_t links = ssize(necklace) - pearls;
    cout << (pearls == 0 || links % pearls == 0 ? "YES" : "NO") << '\n';
}
