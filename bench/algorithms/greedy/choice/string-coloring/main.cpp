#include <string>

class Solution {
public:
    std::string colorString(const std::string& text) {
        std::string colors;
        char lastFirst = 'a';
        char lastSecond = 'a';

        for (char letter : text) {
            if (letter >= lastFirst) {
                lastFirst = letter;
                colors += '0';
            } else if (letter >= lastSecond) {
                lastSecond = letter;
                colors += '1';
            } else {
                return "";
            }
        }

        return colors;
    }
};
