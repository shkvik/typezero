#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t text, v1, v2, t1, t2;
    cin >> text >> v1 >> v2 >> t1 >> t2;
    int64_t first = text * v1 + 2 * t1;
    int64_t second = text * v2 + 2 * t2;

    if (first == second) {
        cout << "Friendship\n";
    } else {
        cout << (first < second ? "First" : "Second") << '\n';
    }
}
