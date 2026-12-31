#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rounds;
    cin >> rounds;
    int64_t balance = 0;

    for (int64_t round = 0; round < rounds; round++) {
        int64_t mishka, chris;
        cin >> mishka >> chris;
        balance += mishka > chris ? 1 : mishka < chris ? -1 : 0;
    }

    cout << (balance == 0 ? "Friendship is magic!^^" : balance > 0 ? "Mishka" : "Chris") << '\n';
}
