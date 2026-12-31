#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string commands;
    cin >> size >> commands;
    int64_t sideways = min(ranges::count(commands, 'L'), ranges::count(commands, 'R'));
    int64_t upright = min(ranges::count(commands, 'U'), ranges::count(commands, 'D'));
    cout << 2 * (sideways + upright) << '\n';
}
