#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    map<char, char> wins = {{'[', '('}, {'(', '8'}, {'8', '['}};
    string first, second;
    cin >> first >> second;
    int64_t score = 0;

    for (size_t place = 0; place < first.size(); place += 2) {
        score += wins[first[place]] == second[place] ? 1 : 0;
        score -= wins[second[place]] == first[place] ? 1 : 0;
    }
    if (score == 0) {
        cout << "TIE\n";
    } else {
        cout << "TEAM " << (score > 0 ? 1 : 2) << " WINS\n";
    }
}
