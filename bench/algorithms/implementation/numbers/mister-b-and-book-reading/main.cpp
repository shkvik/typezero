#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t pages, speed, most, faster, again;
    cin >> pages >> speed >> most >> faster >> again;
    int64_t done = speed;
    int64_t days = 1;

    while (done < pages) {
        speed = min(most, speed + faster);
        done += speed - again;
        days++;
    }

    cout << days << '\n';
}
