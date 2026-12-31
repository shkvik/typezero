#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;
    cout << (length % 2 == 1 ? 0 : (length / 2 - 1) / 2) << '\n';
}
