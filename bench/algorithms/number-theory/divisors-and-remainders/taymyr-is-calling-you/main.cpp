#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t calls, artists, day;
    cin >> calls >> artists >> day;
    cout << day / lcm(calls, artists) << '\n';
}
