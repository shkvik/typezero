#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people, pens, notebooks;
    cin >> people >> pens >> notebooks;
    cout << (min(pens, notebooks) >= people ? "Yes" : "No") << '\n';
}
