#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t entrances, start, walk;
    cin >> entrances >> start >> walk;
    cout << (start - 1 + walk % entrances + entrances) % entrances + 1 << '\n';
}
