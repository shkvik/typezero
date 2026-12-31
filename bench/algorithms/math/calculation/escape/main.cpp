#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    double princess, dragon, delay, fixing, castle;
    cin >> princess >> dragon >> delay >> fixing >> castle;
    int64_t bijous = 0;
    double place = princess * delay;

    while (dragon > princess) {
        place += princess * place / (dragon - princess);

        if (place > castle - 1e-9) {
            break;
        }

        bijous++;
        place += princess * (place / dragon + fixing);
    }

    cout << bijous << '\n';
}
