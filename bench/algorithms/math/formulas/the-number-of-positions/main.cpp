#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people, ahead, behind;
    cin >> people >> ahead >> behind;
    cout << people - max(ahead + 1, people - behind) + 1 << '\n';
}
