#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;
    int64_t fours = ranges::count(digits, '4');
    int64_t sevens = ranges::count(digits, '7');
    cout << (fours + sevens == 0 ? -1 : fours >= sevens ? 4 : 7) << '\n';
}
