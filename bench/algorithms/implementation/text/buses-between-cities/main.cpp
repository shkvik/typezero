#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t every, travel, step, back, hours, minutes;
    char colon;
    cin >> every >> travel >> step >> back >> hours >> colon >> minutes;
    int64_t start = hours * 60 + minutes;
    int64_t met = 0;

    for (int64_t time = 300; time < 1440; time += step) {
        if (time < start + travel && time + back > start) {
            met++;
        }
    }

    cout << met << '\n';
}
