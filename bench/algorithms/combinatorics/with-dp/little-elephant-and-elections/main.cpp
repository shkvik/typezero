#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The numbers up to the limit by the count of lucky digits.
struct Counting {
    string digits;
    array<int64_t, 11> numbers = {};

    void collect(size_t place, int lucky) {
        if (place == digits.size()) {
            numbers[lucky]++;

            return;
        }

        int64_t rest = digits.size() - place - 1;

        for (char digit = '0'; digit <= digits[place]; digit++) {
            int now = lucky + (digit == '4' || digit == '7' ? 1 : 0);

            if (digit == digits[place]) {
                collect(place + 1, now);
                continue;
            }

            int64_t ways = 1;

            for (int64_t more = 0; more <= rest; more++) {
                numbers[now + more] += ways << 3 * (rest - more);
                ways = ways * 2 * (rest - more) / (more + 1);
            }
        }
    }

    int64_t assignFrom(int party, int rest) {
        if (party == 6) {
            return 1;
        }

        int64_t total = 0;

        for (int lucky = 0; lucky <= rest; lucky++) {
            if (numbers[lucky] > 0) {
                int64_t own = numbers[lucky]-- % modulo;
                total = (total + own * assignFrom(party + 1, rest - lucky)) % modulo;
                numbers[lucky]++;
            }
        }

        return total;
    }
};

int main() {
    Counting counting;
    cin >> counting.digits;
    counting.collect(0, 0);
    counting.numbers[0]--;
    int64_t answer = 0;

    for (int lucky = 1; lucky <= 10; lucky++) {
        answer = (answer + counting.numbers[lucky] % modulo * counting.assignFrom(0, lucky - 1)) % modulo;
    }

    cout << answer << '\n';
}
