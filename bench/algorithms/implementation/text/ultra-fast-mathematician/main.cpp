#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string first, second;
    cin >> first >> second;

    for (size_t index = 0; index < first.size(); index++) {
        first[index] = first[index] == second[index] ? '0' : '1';
    }

    cout << first << '\n';
}
