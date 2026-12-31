#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t radius, height;
    cin >> radius >> height;
    int64_t rest = height % radius;
    int64_t top = 4 * rest * rest >= 3 * radius * radius ? 3 : 2 * rest >= radius ? 2 : 1;
    cout << height / radius * 2 + top << '\n';
}
