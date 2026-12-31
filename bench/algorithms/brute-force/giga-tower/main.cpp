#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t floor;
    cin >> floor;
    int64_t climbed = 1;

    while (!to_string(floor + climbed).contains('8')) {
        climbed++;
    }

    cout << climbed << '\n';
}
