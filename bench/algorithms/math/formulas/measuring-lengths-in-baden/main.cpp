#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    cin >> length;
    int64_t inches = (length + 1) / 3;
    cout << inches / 12 << ' ' << inches % 12 << '\n';
}
