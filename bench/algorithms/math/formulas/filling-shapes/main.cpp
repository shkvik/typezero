#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;
    cout << (length % 2 == 0 ? 1LL << (length / 2) : 0) << '\n';
}
