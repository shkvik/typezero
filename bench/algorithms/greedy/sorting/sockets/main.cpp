#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, devices, sockets;
    cin >> size >> devices >> sockets;
    vector<int64_t> filters = readInts(size);
    sort(filters.rbegin(), filters.rend());
    int64_t used = 0;

    while (sockets < devices && used < size) {
        sockets += filters[used] - 1;
        used++;
    }

    cout << (sockets >= devices ? used : -1) << '\n';
}
