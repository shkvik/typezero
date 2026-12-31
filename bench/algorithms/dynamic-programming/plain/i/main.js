import { readWords } from "../../../shared/shared.js";

const kRanks = "6789TJQKA";
const kSuits = "CDSH";
const alice = readWords();
const owners = new Array(36).fill(1);
const kStates = 390625;

for (const card of alice) {
  const suit = kSuits.indexOf(card.at(1) ?? "");

  owners[suit * 9 + kRanks.indexOf(card.at(0) ?? "")] = 0;
}

const known = new Array(2 * kStates).fill(-1);
const steps = [1, 25, 625, 15625];

function moves(state, player) {
  const found = [];

  for (const [suit, step] of steps.entries()) {
    if (step <= 0) {
      continue;
    }

    const own = Math.trunc(state / step) % 25;
    const isMine = (rank) => owners[suit * 9 + rank] === player;

    if (own === 0) {
      if (isMine(3)) {
        found.push(state + step);
      }

      continue;
    }

    const low = Math.trunc((own - 1) / 6);
    const high = (own - 1) % 6;

    if (low < 3 && isMine(2 - low)) {
      found.push(state + 6 * step);
    }

    if (high < 5 && isMine(4 + high)) {
      found.push(state + step);
    }
  }

  return found;
}

function wins(state, player, own, other) {
  if (other === 0) {
    return false;
  }

  const place = 2 * state + player;

  if (known[place] !== -1) {
    return known[place] === 1;
  }

  const next = moves(state, player);
  const isWon =
    next.length === 0
      ? !wins(state, 1 - player, other, own)
      : next.some((goal) => !wins(goal, 1 - player, other, own - 1));

  known[place] = isWon ? 1 : 0;

  return isWon;
}

console.log(wins(0, 0, 18, 18) ? "Alice" : "Bob");
