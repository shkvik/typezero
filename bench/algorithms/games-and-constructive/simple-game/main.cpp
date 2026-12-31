#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, chosen;
    cin >> size >> chosen;
    cout << (size == 1 ? 1 : chosen - 1 >= size - chosen ? chosen - 1 : chosen + 1) << '\n';
}
