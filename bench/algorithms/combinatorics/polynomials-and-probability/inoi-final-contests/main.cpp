#include "../../../shared/shared.hpp"

using namespace std;

class Contest {
    int64_t seats;
    int64_t people;
    int64_t modulo;
    vector<vector<int64_t>> choices;
    // The ways to fill a block of seats and the sums of the steps over them.
    vector<int64_t> ways = {1};
    vector<int64_t> sums = {0};

public:
    Contest(int64_t seats, int64_t people, int64_t modulo)
        : seats(seats), people(people), modulo(modulo), choices(people + 1, vector<int64_t>(people + 1)) {
        for (int64_t all = 0; all <= people; all++) {
            choices[all][0] = 1;

            for (int64_t taken = 1; taken <= all; taken++) {
                choices[all][taken] = (choices[all - 1][taken - 1] + choices[all - 1][taken]) % modulo;
            }
        }
    }

    void fillBlocks() {
        for (int64_t size = 1; size <= people; size++) {
            int64_t sum = 0;

            for (int64_t one = 0; one < size; one++) {
                int64_t other = size - 1 - one;
                int64_t both = ways[one] * ways[other] % modulo;
                int64_t old = (sums[one] * ways[other] + ways[one] * sums[other]) % modulo;
                int64_t walked = (one * (one + 1) + other * (other + 1)) / 2;
                int64_t here = (old * (size + 1) + both * walked) % modulo;
                sum = (sum + here * choices[size - 1][one]) % modulo;
            }

            ways.push_back(power(size + 1, size - 1, modulo) * power(2, size, modulo) % modulo);
            sums.push_back(sum);
        }
    }

    int64_t joinBlocks() const {
        vector<int64_t> allWays(people + 1);
        vector<int64_t> allSums(people + 1);
        allWays[0] = 1;

        for (int64_t gap = 0; gap <= seats - people; gap++) {
            vector<int64_t> nextWays(people + 1);
            vector<int64_t> nextSums(people + 1);

            for (int64_t total = 0; total <= people; total++) {
                int64_t way = 0;
                int64_t sum = 0;

                for (int64_t size = 0; size <= total; size++) {
                    int64_t chosen = choices[total][size];
                    int64_t before = allWays[total - size] * chosen % modulo;
                    int64_t beforeSum = allSums[total - size] * chosen % modulo;
                    way = (way + before * ways[size]) % modulo;
                    sum = (sum + beforeSum * ways[size] % modulo + before * sums[size] % modulo) % modulo;
                }

                nextWays[total] = way;
                nextSums[total] = sum;
            }

            allWays = nextWays;
            allSums = nextSums;
        }

        return allSums[people];
    }
};

int main() {
    int64_t seats, people, modulo;
    cin >> seats >> people >> modulo;
    Contest contest(seats, people, modulo);
    contest.fillBlocks();
    cout << contest.joinBlocks() << '\n';
}
