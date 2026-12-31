#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t weight;
    cin >> weight;
    cout << (weight % 2 == 0 && weight > 2 ? "YES" : "NO") << '\n';
}
