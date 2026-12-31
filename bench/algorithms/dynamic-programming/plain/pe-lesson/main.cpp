#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t students;
    cin >> students;
    int64_t single = ranges::count(readInts(students), 1);
    int64_t before = 1;
    int64_t ways = 1;

    for (int64_t people = 2; people <= single; people++) {
        before = exchange(ways, (ways + (people - 1) * before) % modulo);
    }

    for (int64_t people = single + 1; people <= students; people++) {
        ways = ways * people % modulo;
    }

    cout << ways << '\n';
}
