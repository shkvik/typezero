#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text, part;
    cin >> text >> part;
    size_t size = part.size();
    vector<size_t> starts(size);
    vector<size_t> ends(size);
    size_t place = 0;

    for (size_t index = 0; index < size; index++) {
        place = text.find(part[index], place) + 1;
        starts[index] = place;
    }

    place = text.size();

    for (size_t index = size; index > 0; index--) {
        place = text.rfind(part[index - 1], place - 1);
        ends[index - 1] = place;
    }

    size_t best = max(ends[0], text.size() - starts.back());

    for (size_t index = 1; index < size; index++) {
        best = max(best, ends[index] - starts[index - 1]);
    }

    cout << best << '\n';
}
