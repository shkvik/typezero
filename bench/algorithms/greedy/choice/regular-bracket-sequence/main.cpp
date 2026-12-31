#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t opened, inner, mixed, closed;
    cin >> opened >> inner >> mixed >> closed;
    cout << (opened == closed && (mixed == 0 || opened > 0) ? 1 : 0) << '\n';
}
