#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, seconds;
    string line;
    cin >> size >> seconds >> line;

    for (int64_t second = 0; second < seconds; second++) {
        for (int64_t place = 0; place + 1 < size; place++) {
            if (line[place] == 'B' && line[place + 1] == 'G') {
                swap(line[place], line[place + 1]);
                place++;
            }
        }
    }

    cout << line << '\n';
}
