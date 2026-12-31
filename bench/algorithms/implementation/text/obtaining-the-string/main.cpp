#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string letters, goal;
    cin >> size >> letters >> goal;
    vector<int64_t> moves;

    for (int64_t place = 0; place < size; place++) {
        size_t found = letters.find(goal[place], place);

        if (found == string::npos) {
            cout << "-1\n";

            return 0;
        }

        for (int64_t step = found; step > place; step--) {
            moves.push_back(step);
            swap(letters[step], letters[step - 1]);
        }
    }

    cout << moves.size() << '\n';

    for (int64_t step : moves) {
        cout << step << ' ';
    }
}
