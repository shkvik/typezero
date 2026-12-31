#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t wanted;
    cin >> wanted;
    vector<int64_t> growth = readInts(12);
    sort(growth.rbegin(), growth.rend());
    int64_t height = 0;
    int64_t months = 0;

    while (height < wanted && months < 12) {
        height += growth[months];
        months++;
    }

    cout << (height >= wanted ? months : -1) << '\n';
}
