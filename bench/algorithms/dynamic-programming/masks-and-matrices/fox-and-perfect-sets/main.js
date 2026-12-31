import { multiply, readInt } from "../../../shared/shared.js";

const kModulo = 1000000007;

function solve(most) {
  let ranks = [{ tight: 1, loose: 0 }];

  for (let bit = 29; bit >= 0; bit--) {
    const isOne = ((most >> bit) & 1) === 1;
    const next = [];

    for (let rank = 0; rank <= ranks.length; rank++) {
      const same = ranks[rank] ?? { tight: 0, loose: 0 };
      const lower = ranks[rank - 1] ?? { tight: 0, loose: 0 };
      const even = rank === 0 ? 1 : 1 << (rank - 1);
      const odd = rank === 0 ? 0 : 1 << (rank - 1);
      let tight = multiply(same.tight, isOne ? odd : even, kModulo);
      let loose = multiply(same.loose, even + odd, kModulo) + lower.loose;

      if (isOne) {
        tight += lower.tight;
        loose += multiply(same.tight, even, kModulo);
      }

      next.push({ tight: tight % kModulo, loose: loose % kModulo });
    }

    ranks = next;
  }

  return (
    ranks.reduce((sum, ways) => sum + ways.tight + ways.loose, 0) % kModulo
  );
}

console.log(solve(readInt()));
