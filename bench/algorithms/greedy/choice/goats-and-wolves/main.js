import { readPair } from "../../../shared/shared.js";

const [animals, room] = readPair();
const kFull = 0;
const kSame = 1;
const kNone = 2;
const width = animals + 2;
const steps = new Array(6 * width).fill(-1);
const next = [];
const queue = [];

for (let place = 0; place < 6 * width; place++) {
  next.push(place);
}

function free(place) {
  let root = place;

  while (next[root] !== root) {
    root = next[root];
  }

  let own = place;

  while (own !== root) {
    const after = next[own];

    next[own] = root;
    own = after;
  }

  return root;
}

function visit(place, count) {
  if (steps[place] === -1) {
    steps[place] = count;
    next[place] = place + 1;
    queue.push(place);
  }
}

function reach(side, kind, low, high, count) {
  const from = Math.max(0, animals - high);
  const to = Math.min(animals, animals - low);
  const start = ((1 - side) * 3 + (2 - kind)) * width;
  let wolves = from;

  while (wolves <= to) {
    wolves = free(start + wolves) - start;

    if (wolves > to) {
      break;
    }

    visit(start + wolves, count);

    if (kind === kSame && wolves === animals) {
      visit(((1 - side) * 3 + kFull) * width + wolves, count);
    }

    if (kind === kSame && wolves === 0) {
      visit(((1 - side) * 3 + kNone) * width, count);
    }
  }
}

visit(animals, 0);
visit(width + animals, 0);

for (let head = 0; head < queue.length; head++) {
  const state = queue[head];
  const count = steps[state] + 1;
  const kind = Math.trunc(state / Math.max(1, width)) % 3;
  const side = Math.trunc(Math.trunc(state / Math.max(1, width)) / 3);
  const wolves = state % Math.max(1, width);

  if (kind === kFull) {
    reach(side, kFull, Math.max(0, wolves - room), wolves - 1, count);
    reach(
      side,
      kSame,
      Math.max(0, Math.trunc((animals + wolves - room + 1) / 2)),
      Math.min(wolves, animals - 1),
      count,
    );

    if (animals <= room) {
      const least = Math.max(0, wolves - (room - animals));

      reach(side, kNone, least, wolves, count);
    }
  } else if (kind === kSame) {
    reach(
      side,
      kSame,
      Math.max(0, wolves - Math.trunc(room / 2)),
      wolves - 1,
      count,
    );

    if (wolves > 0) {
      reach(side, kNone, Math.max(0, 2 * wolves - room), wolves, count);
    }
  } else {
    reach(side, kNone, Math.max(0, wolves - room), wolves - 1, count);
  }
}

const ends = [
  steps[(3 + kFull) * width + animals],
  steps[(3 + kSame) * width + animals],
].filter((count) => count >= 0);

console.log(ends.length === 0 ? -1 : Math.min(1000000, ...ends));
