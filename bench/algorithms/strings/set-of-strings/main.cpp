#include "../../shared/shared.hpp"

using namespace std;

int main() {
    size_t count;
    string text;
    cin >> count >> text;
    vector<size_t> starts;

    for (size_t place = 0; place < text.size(); place++) {
        if (text.find(text[place]) == place) {
            starts.push_back(place);
        }
    }
    if (starts.size() < count) {
        cout << "NO\n";

        return 0;
    }

    starts.resize(count);
    starts.push_back(text.size());
    cout << "YES\n";

    for (size_t index = 0; index < count; index++) {
        cout << text.substr(starts[index], starts[index + 1] - starts[index]) << '\n';
    }
}
