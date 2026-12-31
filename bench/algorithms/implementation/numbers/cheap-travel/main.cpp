#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rides, pack, single, special;
    cin >> rides >> pack >> single >> special;
    cout << min(rides * single, rides / pack * special + min(special, rides % pack * single)) << '\n';
}
