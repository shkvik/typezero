#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string players;
    cin >> players;
    cout << (players.contains("0000000") || players.contains("1111111") ? "YES" : "NO") << '\n';
}
