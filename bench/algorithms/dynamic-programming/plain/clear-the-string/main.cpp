#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    string text;
    cin >> length >> text;
    // The fewest moves for each part of the text.
    vector<vector<int64_t>> best(length + 1, vector<int64_t>(length + 1));

    for (int64_t from = length - 1; from >= 0; from--) {
        for (int64_t to = from + 1; to <= length; to++) {
            int64_t fewest = 1 + best[from + 1][to];

            for (int64_t middle = from + 1; middle < to; middle++) {
                if (text[middle] == text[from]) {
                    fewest = min(fewest, best[from + 1][middle] + best[middle][to]);
                }
            }

            best[from][to] = fewest;
        }
    }

    cout << best[0][length] << '\n';
}
