#include "../../shared/shared.hpp"

using namespace std;

const vector<string> notes = {"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "B", "H"};

bool has(const set<int64_t>& places, int64_t first, int64_t second) {
    return ranges::any_of(places, [&](int64_t place) {
        return places.contains((place + first) % 12) && places.contains((place + first + second) % 12);
    });
}

int main() {
    set<int64_t> places;

    for (const string& word : readList<string>(3)) {
        places.insert(ranges::find(notes, word) - notes.begin());
    }

    cout << (has(places, 4, 3) ? "major" : has(places, 3, 4) ? "minor" : "strange") << '\n';
}
