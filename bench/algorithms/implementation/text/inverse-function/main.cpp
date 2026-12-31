#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t limit = 32768;

struct Node {
    string kind;
    int64_t number = 0;
    shared_ptr<Node> left = nullptr;
    shared_ptr<Node> right = nullptr;

    int64_t value(int64_t n, const vector<int64_t>& values) const {
        if (kind == "n") {
            return n;
        }
        if (kind == "number") {
            return number;
        }

        int64_t one = left->value(n, values);

        if (kind == "f") {
            return values[one];
        }

        int64_t other = right->value(n, values);

        switch (kind[0]) {
        case '+':
            return (one + other) % limit;
        case '-':
            return (one - other + limit) % limit;
        case '*':
            return one * other % limit;
        case '/':
            return one / other;
        case '<':
            return one < other ? 1 : 0;
        case '>':
            return one > other ? 1 : 0;
        default:
            return one == other ? 1 : 0;
        }
    }
};

using Tree = shared_ptr<Node>;

struct Step {
    Tree test;
    Tree value;
};

class Parser {
    vector<string> tokens;
    size_t place = 0;

    const string& peek() const {
        return tokens[place];
    }

    string take() {
        return tokens[place++];
    }

    Tree pairOf(const string& kind, Tree left, Tree right) {
        return make_shared<Node>(Node{kind, 0, left, right});
    }

    Tree condition() {
        Tree left = sum();
        string kind = take();

        if (kind == "=") {
            place++;
        }

        return pairOf(kind, left, sum());
    }

    Tree sum() {
        Tree left = product();

        while (peek() == "+" || peek() == "-") {
            string kind = take();
            left = pairOf(kind, left, product());
        }

        return left;
    }

    Tree product() {
        Tree left = factor();

        while (peek() == "*" || peek() == "/") {
            string kind = take();
            left = pairOf(kind, left, factor());
        }

        return left;
    }

    Tree factor() {
        string token = take();

        if (token == "n") {
            return pairOf("n", nullptr, nullptr);
        }
        if (token == "f") {
            place++;
            Tree inner = sum();
            place++;

            return pairOf("f", inner, nullptr);
        }

        return make_shared<Node>(Node{"number", stoll(token)});
    }

public:
    explicit Parser(istream& input) {
        bool isWord = false;

        for (char letter; input.get(letter);) {
            bool isPart = isalnum(letter);

            if (isPart && isWord) {
                tokens.back() += letter;
            } else if (!isspace(letter)) {
                tokens.emplace_back(1, letter);
            }

            isWord = isPart;
        }
    }

    vector<Step> program() {
        vector<Step> steps;

        while (take() != "{") {
            continue;
        }

        while (peek() != "}") {
            Tree test = nullptr;

            if (peek() == "if") {
                place += 2;
                test = condition();
                place++;
            }

            place++;
            steps.push_back({test, sum()});
            place++;
        }

        return steps;
    }
};

int main() {
    int64_t wanted;
    cin >> wanted;
    vector<Step> steps = Parser(cin).program();
    vector<int64_t> values;
    int64_t answer = -1;

    for (int64_t n = 0; n < limit; n++) {
        for (const Step& step : steps) {
            if (!step.test || step.test->value(n, values) == 1) {
                values.push_back(step.value->value(n, values));
                break;
            }
        }
        if (values.back() == wanted) {
            answer = n;
        }
    }

    cout << answer << '\n';
}
