#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, modulo, value;
    cin >> a >> b >> modulo >> value;
    vector<int64_t> places(modulo, -1);
    int64_t step = 0;

    while (places[value] < 0) {
        places[value] = step;
        value = (a * value + b) % modulo;
        step++;
    }

    cout << step - places[value] << '\n';
}
