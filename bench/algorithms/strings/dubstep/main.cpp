#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string song;
    cin >> song;
    string words;

    for (size_t place = 0; place < song.size();) {
        if (song.compare(place, 3, "WUB") == 0) {
            place += 3;
            words += words.empty() || words.back() == ' ' ? "" : " ";
        } else {
            words += song[place++];
        }
    }

    cout << words << '\n';
}
