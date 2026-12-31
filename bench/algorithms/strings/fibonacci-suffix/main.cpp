#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t direct = 16;
constexpr int64_t many = 2'000'000'000'000'000'000;

int64_t occurrences(const string& text, const string& part) {
    int64_t count = 0;

    for (size_t from = text.find(part); from != string::npos; from = text.find(part, from + 1)) {
        count++;
    }

    return count;
}

int64_t countIn(const vector<string>& words, int64_t number, const string& part) {
    vector<int64_t> counts;

    for (const string& word : words) {
        counts.push_back(occurrences(word, part));
    }
    if (number <= direct) {
        return counts[number];
    }

    array<int64_t, 2> cross = {
        counts[direct] - counts[direct - 1] - counts[direct - 2],
        counts[direct - 1] - counts[direct - 2] - counts[direct - 3],
    };

    int64_t before = counts[direct - 1];
    int64_t last = counts[direct];

    for (int64_t index = direct + 1; index <= number; index++) {
        before = exchange(last, min(many, before + last + cross[(index - direct) % 2]));
    }

    return last;
}

int main() {
    int64_t number, order, limit;
    cin >> number >> order >> limit;
    vector<string> words = {"0", "1"};

    while (ssize(words) <= direct) {
        words.push_back(words[words.size() - 2] + words.back());
    }

    const string& whole = words[min(number, direct)];
    int64_t rest = order;
    string result;

    while (ssize(result) < limit) {
        if (!result.empty() && whole.ends_with(result) && --rest == 0) {
            break;
        }

        int64_t zeros = countIn(words, number, result + '0');

        if (rest <= zeros) {
            result += '0';
        } else {
            rest -= zeros;
            result += '1';
        }
    }

    cout << result << '\n';
}
