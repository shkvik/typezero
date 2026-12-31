#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string first, second;
    cin >> first >> second;
    string best = first + second[0];

    for (size_t size = 1; size <= first.size(); size++) {
        best = min(best, first.substr(0, size) + second[0]);
    }

    cout << best << '\n';
}
