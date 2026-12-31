#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, first;
    cin >> size >> first;
    vector<int64_t> answer(size + 1);
    vector<int64_t> ways(size + 1);
    ways[0] = 1;
    int64_t least = 0;

    for (int64_t step = first; least + step <= size; step++) {
        least += step;
        vector<int64_t> later(size + 1);

        for (int64_t place = least; place <= size; place++) {
            later[place] = (ways[place - step] + later[place - step]) % modulo;
            answer[place] = (answer[place] + later[place]) % modulo;
        }

        ways = later;
    }

    for (int64_t place = 1; place <= size; place++) {
        cout << answer[place] << ' ';
    }
}
