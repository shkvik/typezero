import { readInt, readText } from "../../../shared/shared.js";

const kModulo = 1000000007;
const kMasks = 1 << 20;
const size = readInt();
const bits = [...readText()].map((bit) => (bit === "1" ? 1 : 0));

function cuts() {
  const rows = [];
  let total = 0;
  let pending = new Array(kMasks).fill(0);

  for (let row = 0; row < 6; row++) {
    rows.push(new Array(kMasks).fill(0));
  }

  for (let place = 0; place <= size; place++) {
    const arrived = rows[place % 6] ?? [];

    for (let most = 1; most <= 20; most++) {
      total += arrived[(1 << most) - 1] ?? 0;
    }

    const isKept = place > 0 && (bits[place - 1] ?? 0) === 0;

    for (let mask = 0; mask < kMasks; mask++) {
      const own = arrived[mask] ?? 0;
      const sum = isKept ? (pending[mask] ?? 0) + own : own;

      if (mask >= 0 && mask < pending.length) {
        pending[mask] = sum >= kModulo ? sum - kModulo : sum;
      }
    }

    if (0 >= 0 && 0 < pending.length) {
      pending[0] += 1;
    }
    arrived.fill(0);

    if ((bits[place] ?? 0) === 0) {
      continue;
    }

    let value = 0;

    for (let length = 1; length <= 5 && place + length <= size; length++) {
      value = value * 2 + (bits[place + length - 1] ?? 0);

      if (value > 20) {
        break;
      }

      const goal = rows[(place + length) % 6] ?? [];
      const bit = 1 << (value - 1);

      for (let mask = 0; mask < kMasks; mask++) {
        const count = pending[mask] ?? 0;

        if (count > 0) {
          const cell = mask | bit;
          const sum = (goal[cell] ?? 0) + count;

          if (cell >= 0 && cell < goal.length) {
            goal[cell] = sum >= kModulo ? sum - kModulo : sum;
          }
        }
      }
    }
  }

  return total % kModulo;
}

console.log(cuts());
