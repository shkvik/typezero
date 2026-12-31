#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t spots, trees, height;
    cin >> spots >> trees >> height;
    Factorials factorials(spots + trees, modulo);
    int64_t unused = spots - (height + 1) * trees;
    int64_t alleys = 0;

    for (int64_t both = 0; both <= trees && both * height <= unused; both++) {
        int64_t chosen = factorials.choose(trees, both) * power(2, trees - both, modulo) % modulo;
        int64_t part = chosen * factorials.choose(unused - both * height + trees, trees) % modulo;
        alleys += both % 2 == 0 ? part : modulo - part;
    }

    cout << alleys % modulo << '\n';
}
