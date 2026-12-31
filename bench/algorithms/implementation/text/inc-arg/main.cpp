#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    size_t size;
    string bits;
    cin >> size >> bits;
    cout << min(size, bits.find('0') + 1 == 0 ? size : bits.find('0') + 1) << '\n';
}
