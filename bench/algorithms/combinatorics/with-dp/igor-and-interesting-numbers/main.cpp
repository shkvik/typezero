#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t most = 4'000'000'000;

array<array<int64_t, 20>, 20> chooseTable() {
    array<array<int64_t, 20>, 20> table = {};

    for (int row = 0; row < 20; row++) {
        table[row][0] = 1;

        for (int taken = 1; taken <= row; taken++) {
            table[row][taken] = table[row - 1][taken - 1] + table[row - 1][taken];
        }
    }

    return table;
}

const array<array<int64_t, 20>, 20> choices = chooseTable();

// The strings of a length where each digit can still be used so many times.
int64_t stringsOf(const vector<int64_t>& rooms, int64_t length) {
    vector<int64_t> ways(length + 1);
    ways[0] = 1;

    for (int64_t room : rooms) {
        vector<int64_t> later(length + 1);

        for (int64_t used = 0; used <= length; used++) {
            for (int64_t added = 0; added <= min(room, length - used); added++) {
                int64_t sum = min(most, ways[used] * choices[length - used][added]);
                later[used + added] = min(most, later[used + added] + sum);
            }
        }

        ways = later;
    }

    return ways[length];
}

int main() {
    int64_t order, room;
    cin >> order >> room;
    vector<int64_t> rooms(16, room);
    int64_t length = 1;
    rooms[1]--;

    for (int64_t own = 15; own < order; own = 15 * stringsOf(rooms, length - 1)) {
        order -= own;
        length++;
    }

    rooms[1]++;
    string answer;

    for (int64_t place = 0; place < length; place++) {
        for (int digit = place == 0 ? 1 : 0; digit < 16; digit++) {
            if (rooms[digit] == 0) {
                continue;
            }

            rooms[digit]--;
            int64_t own = stringsOf(rooms, length - place - 1);

            if (own >= order) {
                answer += "0123456789abcdef"[digit];
                break;
            }

            order -= own;
            rooms[digit]++;
        }
    }

    cout << answer << '\n';
}
