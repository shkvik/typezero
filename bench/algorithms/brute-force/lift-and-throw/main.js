import { readTriple } from "../../shared/shared.js";

const starts = [];
const moves = [];
const throws = [];

for (let index = 0; index < 3; index++) {
  const [start, move, reach] = readTriple();

  starts.push(start);
  moves.push(move);
  throws.push(reach);
}

const seen = new Array(1 << 24).fill(0);
const stack = [starts[0] | (starts[1] << 6) | (starts[2] << 12)];
const best = [Math.max(0, ...starts)];

function visit(state) {
  const word = state >> 6;
  const bit = 1 << (state & 63);

  if ((seen[word] & bit) === 0) {
    seen[word] = seen[word] | bit;
    stack.push(state);
  }
}

function placed(state, who, place) {
  best.push(Math.max(best.pop() ?? 0, place));

  return (state & ~(63 << (6 * who))) | (Math.min(place, 63) << (6 * who));
}

function placeOf(state, who) {
  return (state >> (6 * who)) & 63;
}

function flag(state, bit) {
  return ((state >> (18 + bit)) & 1) === 1;
}

function heldBy(state, who) {
  if (!flag(state, 3 + who) || flag(state, 6 + who)) {
    return -1;
  }

  return (who + (flag(state, 9 + who) ? 2 : 1)) % 3;
}

function explore(state) {
  const held = [heldBy(state, 0), heldBy(state, 1), heldBy(state, 2)];

  for (let who = 0; who < 3; who++) {
    const place = placeOf(state, who);
    const load = held[who];

    if (held.includes(who)) {
      continue;
    }

    const isFree = (goal) =>
      goal !== placeOf(state, (who + 1) % 3) &&
      goal !== placeOf(state, (who + 2) % 3);

    if (load === -1 && !flag(state, who)) {
      const range = moves[who];

      for (
        let goal = Math.max(1, place - range);
        goal <= place + range;
        goal++
      ) {
        if (isFree(goal)) {
          visit(placed(state, who, goal) | (1 << (18 + who)));
        }
      }
    }

    if (load === -1 && !flag(state, 3 + who)) {
      for (let turn = 1; turn <= 2; turn++) {
        const other = (who + turn) % 3;

        if (
          Math.abs(placeOf(state, other) - place) === 1 &&
          !held.includes(other)
        ) {
          const taken = state | (1 << (21 + who)) | ((turn - 1) << (27 + who));
          const second = held[other];
          const lifted = placed(taken, other, place);

          visit(second === -1 ? lifted : placed(lifted, second, place));
        }
      }
    }

    if (load !== -1) {
      const range = throws[who];
      const second = held[load];
      const third = 3 - who - load;

      for (
        let goal = Math.max(1, place - range);
        goal <= place + range;
        goal++
      ) {
        const isTaken =
          goal === place || (second === -1 && goal === placeOf(state, third));

        if (isTaken) {
          continue;
        }

        const freed = (state | (1 << (24 + who))) & ~(1 << (27 + who));
        const thrown = placed(freed, load, goal);

        visit(second === -1 ? thrown : placed(thrown, second, goal));
      }
    }
  }
}

while (stack.length > 0) {
  explore(stack.pop() ?? 0);
}

console.log(best[0]);
