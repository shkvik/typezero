#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> lights = readInts(size);
    int64_t turned = 0;

    for (int64_t index = 1; index + 1 < size; index++) {
        if (lights[index - 1] == 1 && lights[index] == 0 && lights[index + 1] == 1) {
            lights[index + 1] = 0;
            turned++;
        }
    }

    cout << turned << '\n';
}
