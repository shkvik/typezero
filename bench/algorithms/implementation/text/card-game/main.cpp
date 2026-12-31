#include "../../../shared/shared.hpp"

using namespace std;

size_t rankOf(const string& card) {
    return string("6789TJQKA").find(card[0]);
}

int main() {
    char trump;
    string first, second;
    cin >> trump >> first >> second;
    bool beats = first[1] == second[1] ? rankOf(first) > rankOf(second) : first[1] == trump;
    cout << (beats ? "YES" : "NO") << '\n';
}
