#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t boys, girls, players;
    cin >> boys >> girls >> players;
    cout << min(boys, players) - max<int64_t>(0, players - girls) + 1 << '\n';
}
