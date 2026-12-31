#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string expression;
    cin >> expression;
    int64_t result = 0;
    int64_t operand = 0;
    int64_t sign = 1;

    for (char symbol : expression) {
        if (symbol == '+' || symbol == '-') {
            result += sign * operand;
            operand = symbol == '+' ? -5 : -3;
            sign = symbol == '+' ? 1 : -1;
        } else {
            operand = operand * 10 + (symbol - '0');
        }
    }

    cout << result + sign * operand << '\n';
}
