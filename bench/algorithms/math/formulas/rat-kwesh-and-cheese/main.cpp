#include "../../../shared/shared.hpp"

using namespace std;

struct Key {
    string name;
    int sign;
    double size;

    bool isLess(const Key& other) const {
        return sign < other.sign || (sign == other.sign && size + 1e-11 < other.size);
    }
};

// The logarithm of the logarithm of base^exponent, with a sign for a base below 1.
Key keyOf(const string& name, double base, double exponent) {
    if (base == 1) {
        return {name, 0, 0};
    }

    double size = exponent + log(abs(log(base)));

    return base > 1 ? Key{name, 1, size} : Key{name, -1, -size};
}

Key tower(const string& name, double base, double middle, double top) {
    return keyOf(name, base, top * log(middle));
}

Key product(const string& name, double base, double one, double other) {
    return keyOf(name, base, log(one) + log(other));
}

int main() {
    double x, y, z;
    cin >> x >> y >> z;
    vector<Key> powers = {
        tower("x^y^z", x, y, z),     tower("x^z^y", x, z, y),     product("(x^y)^z", x, y, z),
        product("(x^z)^y", x, z, y), tower("y^x^z", y, x, z),     tower("y^z^x", y, z, x),
        product("(y^x)^z", y, x, z), product("(y^z)^x", y, z, x), tower("z^x^y", z, x, y),
        tower("z^y^x", z, y, x),     product("(z^x)^y", z, x, y), product("(z^y)^x", z, y, x),
    };

    auto best = ranges::find_if(powers, [&](const Key& own) {
        return ranges::none_of(powers, [&](const Key& other) { return own.isLess(other); });
    });

    cout << best->name << '\n';
}
