#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    cout << a * b + b * c + c * a - a - b - c + 1 << '\n';
}
