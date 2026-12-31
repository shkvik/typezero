#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t limak, bob;
    cin >> limak >> bob;
    int64_t years = 0;

    while (limak <= bob) {
        limak *= 3;
        bob *= 2;
        years++;
    }

    cout << years << '\n';
}
