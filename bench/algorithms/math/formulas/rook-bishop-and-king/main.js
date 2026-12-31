import { readInts } from "../../../shared/shared.js";

class Rook {
  moves(rows, columns) {
    return rows === 0 || columns === 0 ? 1 : 2;
  }
}

class Bishop {
  moves(rows, columns) {
    if ((rows + columns) % 2 === 1) {
      return 0;
    }

    return rows === columns ? 1 : 2;
  }
}

class King {
  moves(rows, columns) {
    return Math.max(rows, columns);
  }
}

const [r1 = 0, c1 = 0, r2 = 0, c2 = 0] = readInts();
const pieces = [new Rook(), new Bishop(), new King()];
const moves = pieces.map((piece) =>
  piece.moves(Math.abs(r1 - r2), Math.abs(c1 - c2)),
);

console.log(moves.join(" "));
