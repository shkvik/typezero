#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t ships, bases;
    cin >> ships >> bases;
    cout << (ships == bases ? "Yes" : "No") << '\n';
}
