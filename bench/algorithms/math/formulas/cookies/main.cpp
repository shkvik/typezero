#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    cout << (size == 0 ? 1 : power(3, size - 1, 1'000'003)) << '\n';
}
