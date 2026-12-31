#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> files = readInts(size);
    int64_t total = accumulate(files.begin(), files.end(), 0LL);
    vector<bool> seen(101);
    seen[0] = true;
    int64_t copied = 0;

    for (int64_t file : files) {
        for (int64_t own = 1; own <= file; own++) {
            copied++;
            int64_t percent = 100 * own / file;

            if (percent == 100 * copied / total) {
                seen[percent] = true;
            }
        }
    }

    for (int percent = 0; percent <= 100; percent++) {
        if (seen[percent]) {
            cout << percent << '\n';
        }
    }
}
