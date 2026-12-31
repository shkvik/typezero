#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t stones;
    cin >> stones;
    cout << stones / 3 * 2 + min<int64_t>(stones % 3, 1) << '\n';
}
