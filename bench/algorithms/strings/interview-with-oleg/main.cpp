#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string text;
    cin >> size >> text;
    string result;

    for (size_t place = 0; place < text.size();) {
        if (text.compare(place, 3, "ogo") != 0) {
            result += text[place++];
            continue;
        }

        place += 3;

        while (place < text.size() && text.compare(place, 2, "go") == 0) {
            place += 2;
        }

        result += "***";
    }

    cout << result << '\n';
}
