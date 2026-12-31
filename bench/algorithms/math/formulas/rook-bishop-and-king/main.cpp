#include "../../../shared/shared.hpp"

using namespace std;

struct Piece {
    virtual ~Piece() = default;
    virtual int64_t moves(int64_t rows, int64_t columns) const = 0;
};

struct Rook : Piece {
    int64_t moves(int64_t rows, int64_t columns) const override {
        return rows == 0 || columns == 0 ? 1 : 2;
    }
};

struct Bishop : Piece {
    int64_t moves(int64_t rows, int64_t columns) const override {
        if ((rows + columns) % 2 == 1) {
            return 0;
        }

        return rows == columns ? 1 : 2;
    }
};

struct King : Piece {
    int64_t moves(int64_t rows, int64_t columns) const override {
        return max(rows, columns);
    }
};

int main() {
    int64_t r1, c1, r2, c2;
    cin >> r1 >> c1 >> r2 >> c2;
    Rook rook;
    Bishop bishop;
    King king;

    for (const Piece* piece : initializer_list<const Piece*>{&rook, &bishop, &king}) {
        cout << piece->moves(abs(r1 - r2), abs(c1 - c2)) << ' ';
    }
}
