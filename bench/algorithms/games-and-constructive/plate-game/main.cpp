#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length, width, radius;
    cin >> length >> width >> radius;
    cout << (min(length, width) >= 2 * radius ? "First" : "Second") << '\n';
}
