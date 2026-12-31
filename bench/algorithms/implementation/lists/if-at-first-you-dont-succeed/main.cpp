#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, both, group;
    cin >> first >> second >> both >> group;
    int64_t passed = first + second - both;
    bool isFine = both <= min(first, second) && passed < group;
    cout << (isFine ? group - passed : -1) << '\n';
}
