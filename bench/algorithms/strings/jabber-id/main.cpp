#include "../../shared/shared.hpp"

using namespace std;

bool isWord(const string& text) {
    auto isLetter = [](char letter) {
        return isalnum(letter) || letter == '_';
    };

    return text.size() >= 1 && text.size() <= 16 && ranges::all_of(text, isLetter);
}

bool isCorrect(const string& text) {
    size_t at = text.find('@');

    if (at == string::npos || !isWord(text.substr(0, at))) {
        return false;
    }

    string host = text.substr(at + 1);
    size_t slash = host.find('/');

    if (slash != string::npos) {
        if (!isWord(host.substr(slash + 1))) {
            return false;
        }

        host.erase(slash);
    }
    if (host.empty() || host.size() > 32 || host.back() == '.') {
        return false;
    }

    stringstream stream(host);

    for (string word; getline(stream, word, '.');) {
        if (!isWord(word)) {
            return false;
        }
    }

    return true;
}

int main() {
    string text;
    cin >> text;
    cout << (isCorrect(text) ? "YES" : "NO") << '\n';
}
