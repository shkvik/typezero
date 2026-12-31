#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, humps;
    cin >> size >> humps;
    // The camels by the last height and the number of humps, going up or down at the end.
    vector<vector<int64_t>> none(5, vector<int64_t>(humps + 2));
    vector<vector<int64_t>> up = none;
    vector<vector<int64_t>> down = none;

    for (int second = 2; second < 5; second++) {
        up[second][1] = second - 1;
    }

    for (int64_t place = 3; place <= size; place++) {
        vector<vector<int64_t>> laterUp = none;
        vector<vector<int64_t>> laterDown = none;

        for (int before = 1; before < 5; before++) {
            for (int height = 1; height < 5; height++) {
                for (int64_t hump = 1; hump <= humps; hump++) {
                    if (height > before) {
                        laterUp[height][hump] += up[before][hump];
                        laterUp[height][hump + 1] += down[before][hump];
                    } else if (height < before) {
                        laterDown[height][hump] += up[before][hump] + down[before][hump];
                    }
                }
            }
        }

        up = laterUp;
        down = laterDown;
    }

    int64_t camels = 0;

    for (const vector<int64_t>& row : down) {
        camels += row[humps];
    }

    cout << camels << '\n';
}
