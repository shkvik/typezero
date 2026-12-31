import { multiply, power, readInt, readInts } from "../../../shared/shared.js";

const MODULO = 1000000007;
const size = readInt();
const share = power(100, MODULO - 2, MODULO);
const places = [];
const groups = Array.from({ length: size + 1 }, () => []);

function times(one, other) {
  return multiply(one, other, MODULO);
}

for (let set = 0; set < 1 << size; set++) {
  const count = set.toString(2).replaceAll("0", "").length;

  places.push(groups[count].length);
  groups[count].push(set);
}

/** A state is a set of the sets of columns that can be matched, all of one size: up to 35 bits. */
let states = new Map([[1n, 1]]);

for (const group of groups.slice(0, size)) {
  let weights = [1];

  for (const percent of readInts()) {
    const own = times(percent, share);
    const other = times(100 - percent, share);

    weights = [...weights.map((weight) => times(weight, other)), ...weights.map((weight) => times(weight, own))];
  }

  const next = new Map();

  for (const [state, chance] of states) {
    const known = group.filter((_, index) => ((state >> BigInt(index)) & 1n) === 1n);
    let goals = [0n];

    for (let place = 0; place < size; place++) {
      const free = known.filter((set) => ((set >> place) & 1) === 0);
      const moved = free.reduce((all, set) => all | (1n << BigInt(places[set | (1 << place)])), 0n);

      goals = [...goals, ...goals.map((goal) => goal | moved)];
    }

    for (const [edges, goal] of goals.entries()) {
      const own = times(chance, weights[edges]);

      if (own !== 0 && goal !== 0n) {
        next.set(goal, ((next.get(goal) ?? 0) + own) % MODULO);
      }
    }
  }

  states = next;
}

console.log(states.get(1n) ?? 0);
