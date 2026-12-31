import { Table, readPair, readText } from "../../../shared/shared.js";

const [size, time] = readPair();
const kFar = 1000;
const cells = size * size;

function readMap() {
  const letters = [];

  for (let row = 0; row < size; row++) {
    letters.push(...readText());
  }

  return letters;
}

const people = readMap();

readText();

const capsules = readMap();
const isLab = (cell) => {
  const letter = people[cell] ?? "Y";

  return letter !== "Y" && letter !== "Z";
};

function near(cell) {
  const row = Math.trunc(cell / Math.max(1, size));
  const column = cell % Math.max(1, size);
  const list = [];

  if (row > 0) {
    list.push(cell - size);
  }

  if (row + 1 < size) {
    list.push(cell + size);
  }

  if (column > 0) {
    list.push(cell - 1);
  }

  if (column + 1 < size) {
    list.push(cell + 1);
  }

  return list.filter((other) => isLab(other));
}

const infected = new Array(cells).fill(kFar);
const spread = [people.indexOf("Z")];

infected[spread[0]] = 0;

for (let head = 0; head < spread.length; head++) {
  const cell = spread[head];

  for (const next of near(cell)) {
    if (infected[next] === kFar) {
      infected[next] = infected[cell] + 1;
      spread.push(next);
    }
  }
}

function reachable(start) {
  const steps = new Array(cells).fill(-1);
  const queue = [start];

  steps[start] = 0;

  for (let head = 0; head < queue.length; head++) {
    const cell = queue[head];
    const step = steps[cell] + 1;

    if (step > time || step > infected[cell]) {
      continue;
    }

    for (const next of near(cell)) {
      if (steps[next] === -1 && step <= infected[next]) {
        steps[next] = step;
        queue.push(next);
      }
    }
  }

  return queue;
}

const goals = [];
const left = [];
const room = [];
const flows = new Table(cells, cells, 0);

for (let cell = 0; cell < cells; cell++) {
  goals.push(isLab(cell) ? reachable(cell) : []);
  left.push(Math.max(0, "0123456789".indexOf(people[cell] ?? "")));
  room.push(Math.max(0, "0123456789".indexOf(capsules[cell] ?? "")));
}

function rescue(start) {
  const from = new Array(cells).fill(-1);
  const back = new Array(cells).fill(-1);
  const queue = [start];

  back[start] = start;

  for (let head = 0; head < queue.length; head++) {
    const cell = queue[head];

    for (const goal of goals[cell] ?? []) {
      if (from[goal] !== -1) {
        continue;
      }

      from[goal] = cell;

      if (room[goal] > 0) {
        let place = goal;

        room[goal] += -1;

        while (true) {
          const own = from[place];

          flows.add(own, place, 1);

          if (own === start) {
            return true;
          }

          place = back[own];
          flows.add(own, place, -1);
        }
      }

      for (let other = 0; other < cells; other++) {
        if (back[other] === -1 && flows.get(other, goal) > 0) {
          back[other] = goal;
          queue.push(other);
        }
      }
    }
  }

  return false;
}

function main() {
  let saved = 0;

  for (const [cell, count] of left.entries()) {
    for (let person = 0; person < count; person++) {
      if (!rescue(cell)) {
        break;
      }

      saved++;
    }
  }

  console.log(saved);
}

main();
