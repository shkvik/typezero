#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    cout << (count % 4 == 1 || count % 4 == 2 ? 1 : 0) << '\n';
}
