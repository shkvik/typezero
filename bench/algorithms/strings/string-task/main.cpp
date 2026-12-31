#include <cctype>
#include <string>
#include <string_view>

class Solution {
public:
    std::string processString(std::string text) {
        constexpr std::string_view vowels = "aoyeui";
        std::string result;

        for (char& letter : text) {
            letter = static_cast<char>(std::tolower(static_cast<unsigned char>(letter)));
        }

        for (char letter : text) {
            if (vowels.find(letter) == std::string_view::npos) {
                result += '.';
                result += letter;
            }
        }

        return result;
    }
};
