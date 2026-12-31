#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b;
    cin >> a >> b;
    int64_t toDasha = 0;
    int64_t toMasha = 0;
    int64_t first = a;
    int64_t second = b;
    int64_t time = 0;

    while (true) {
        int64_t moment = min(first, second);
        (first < second || (first == second && a > b) ? toDasha : toMasha) += moment - time;

        if (first == second) {
            break;
        }

        time = moment;

        if (first == moment) {
            first += a;
        } else {
            second += b;
        }
    }

    cout << (toDasha == toMasha ? "Equal" : toDasha > toMasha ? "Dasha" : "Masha") << '\n';
}
