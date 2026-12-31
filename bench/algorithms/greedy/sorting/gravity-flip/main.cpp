#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> columns = readInts(size);
    sort(columns.begin(), columns.end());

    for (int64_t column : columns) {
        cout << column << ' ';
    }
}
