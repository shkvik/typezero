#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    cout << min<int64_t>(text.size(), 2 * ranges::count(text, 'a') - 1) << '\n';
}
