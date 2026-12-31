#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string first, last;
    cin >> first >> last;
    cout << (first == last ? first : "1") << '\n';
}
