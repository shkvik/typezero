#include "../../shared/shared.hpp"

using namespace std;

const vector<string> small = {"zero",    "one",     "two",       "three",    "four",
                              "five",    "six",     "seven",     "eight",    "nine",
                              "ten",     "eleven",  "twelve",    "thirteen", "fourteen",
                              "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"};
const vector<string> tens = {"twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"};

int main() {
    int64_t score;
    cin >> score;

    if (score < 20) {
        cout << small[score] << '\n';
    } else if (score % 10 == 0) {
        cout << tens[score / 10 - 2] << '\n';
    } else {
        cout << tens[score / 10 - 2] << '-' << small[score % 10] << '\n';
    }
}
