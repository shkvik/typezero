#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t wanted;
    cin >> wanted;
    cout << __builtin_popcountll(wanted) << '\n';
}
