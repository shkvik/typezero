import { readInts, readPair } from "../../../shared/shared.js";

const kFar = 1000000000;
const [crossroads = 0, streets = 0, people = 0, waiting = 0, crowd = 0] =
  readInts();
const homes = readInts();
const time = crossroads + people + 1;
const source = crossroads * time;
const sink = source + 1;
const arcs = [];
const near = [];

for (let node = 0; node <= sink; node++) {
  near.push([]);
}

function connect(from, to, room, cost, isSquare) {
  near[from]?.push(arcs.length);
  near[to]?.push(arcs.length);
  arcs.push({ from, to, room, cost, isSquare, flow: 0 });
}

for (const home of homes) {
  connect(source, (home - 1) * time, 1, 0, false);
}

for (let moment = 0; moment < time; moment++) {
  connect(moment, sink, people, moment * waiting, false);

  for (let place = 0; place < crossroads && moment + 1 < time; place++) {
    const node = place * time + moment;

    connect(node, node + 1, people, 0, false);
  }
}

for (let street = 0; street < streets; street++) {
  const [x, y] = readPair();

  for (let moment = 0; moment + 1 < time; moment++) {
    const first = (x - 1) * time + moment;
    const second = (y - 1) * time + moment;

    connect(first, second + 1, people, crowd, true);
    connect(second, first + 1, people, crowd, true);
  }
}

function costOf(arc, isBack) {
  if (!arc.isSquare) {
    return isBack ? -arc.cost : arc.cost;
  }

  return isBack
    ? -arc.cost * (2 * arc.flow - 1)
    : arc.cost * (2 * arc.flow + 1);
}

function change(index, step) {
  const arc = arcs[index];

  if (arc !== undefined) {
    arc.flow += step;
  }
}

function send() {
  const costs = new Array(sink + 1).fill(kFar);
  const through = new Array(sink + 1).fill(-1);
  const isQueued = new Array(sink + 1).fill(0);
  const queue = [source];

  costs[source] = 0;

  for (let head = 0; head < queue.length; head++) {
    const node = queue[head];

    isQueued[node] = 0;

    for (const index of near[node] ?? []) {
      const arc = arcs[index];

      if (arc === undefined) {
        continue;
      }

      const isBack = arc.to === node;

      if (isBack ? arc.flow === 0 : arc.flow === arc.room) {
        continue;
      }

      const goal = isBack ? arc.from : arc.to;
      const cost = costs[node] + costOf(arc, isBack);

      if (cost < costs[goal]) {
        costs[goal] = cost;
        through[goal] = index;

        if (isQueued[goal] === 0) {
          isQueued[goal] = 1;
          queue.push(goal);
        }
      }
    }
  }

  let node = sink;

  while (node !== source) {
    const index = through[node];
    const arc = arcs[index];

    if (arc === undefined) {
      break;
    }

    const isForward = arc.to === node;

    node = isForward ? arc.from : arc.to;
    change(index, isForward ? 1 : -1);
  }

  return costs[sink];
}

function main() {
  let discontent = 0;

  for (let person = 0; person < people; person++) {
    discontent += send();
  }

  console.log(discontent);
}

main();
