#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t aliens, modulo;
    cin >> aliens >> modulo;
    cout << (power(3, aliens, modulo) + modulo - 1) % modulo << '\n';
}
