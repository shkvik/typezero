#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t platforms, jump, step, length;
    cin >> platforms >> jump >> step >> length;
    int64_t place = 0;

    for (int64_t index = 0; index < platforms && place >= index * step; index++) {
        place = max(place, ((index * step + length) / jump + 1) * jump);
    }

    cout << place << '\n';
}
