#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t largest, sum;
    cin >> largest >> sum;
    cout << (sum + largest - 1) / largest << '\n';
}
