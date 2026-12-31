#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t last;
    cin >> last;
    cout << (last % 2 == 0 ? last / 2 : -(last + 1) / 2) << '\n';
}
