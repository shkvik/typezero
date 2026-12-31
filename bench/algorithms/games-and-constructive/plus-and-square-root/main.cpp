#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t levels;
    cin >> levels;
    cout << "2\n";

    for (int64_t level = 2; level <= levels; level++) {
        cout << level * (level + 1) * (level + 1) - (level - 1) << '\n';
    }
}
