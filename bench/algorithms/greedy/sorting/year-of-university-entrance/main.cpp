#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> years = readInts(size);
    sort(years.begin(), years.end());
    cout << years[size / 2] << '\n';
}
