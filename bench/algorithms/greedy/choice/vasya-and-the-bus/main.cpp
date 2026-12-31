#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t adults, kids;
    cin >> adults >> kids;

    if (adults == 0 && kids > 0) {
        cout << "Impossible\n";
    } else {
        cout << max(adults, kids) << ' ' << adults + max<int64_t>(0, kids - 1) << '\n';
    }
}
