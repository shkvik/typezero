#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second, between;
    cin >> first >> second >> between;
    cout << min({first + second + between, 2 * (first + second), 2 * (first + between),
                 2 * (second + between)})
         << '\n';
}
