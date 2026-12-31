import { readPair } from "../../shared/shared.js";

const [count, place] = readPair();
const teams = [];

for (let index = 0; index < count; index++) {
  const [solved, penalty] = readPair();

  teams.push({ solved, penalty });
}

teams.sort((a, b) =>
  a.solved === b.solved ? a.penalty - b.penalty : b.solved - a.solved,
);

const wanted = teams[place - 1];

console.log(
  teams.filter(
    (team) =>
      team.solved === wanted?.solved && team.penalty === wanted?.penalty,
  ).length,
);
