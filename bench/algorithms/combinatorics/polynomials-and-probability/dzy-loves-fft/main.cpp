#include "../../../shared/shared.hpp"

using namespace std;

struct Random {
    int64_t state;

    int64_t index(int64_t limit) {
        state = (state * 37 + 10007) % 1'000'000'007;

        return state % limit;
    }

    void shuffleList(vector<int64_t>& list) {
        for (size_t place = 0; place < list.size(); place++) {
            swap(list[place], list[index(place + 1)]);
        }
    }
};

int main() {
    int64_t size, ones;
    Random random;
    cin >> size >> ones >> random.state;
    vector<int64_t> a(size);
    vector<int64_t> b(size);
    iota(a.begin(), a.end(), 1);
    fill(b.begin(), b.begin() + ones, 1);
    random.shuffleList(a);
    random.shuffleList(b);
    vector<int64_t> places(size + 1);
    vector<int64_t> marked;

    for (int64_t index = 0; index < size; index++) {
        places[a[index]] = index;

        if (b[index] == 1) {
            marked.push_back(index);
        }
    }

    // One of the largest numbers fits as a rule; if not, there are few ones to look through.
    auto largest = [&](int64_t index) {
        for (int64_t value = size; value > max<int64_t>(0, size - 40); value--) {
            if (places[value] <= index && b[index - places[value]] == 1) {
                return value;
            }
        }

        int64_t best = 0;

        for (size_t order = 0; order < marked.size() && marked[order] <= index; order++) {
            best = max(best, a[index - marked[order]]);
        }

        return best;
    };

    for (int64_t index = 0; index < size; index++) {
        cout << largest(index) << '\n';
    }
}
