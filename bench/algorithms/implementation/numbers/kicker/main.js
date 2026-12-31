import { readPair } from "../../../shared/shared.js";

function readTeams() {
  const [firstDefence, firstAttack] = readPair();
  const [secondDefence, secondAttack] = readPair();

  return [
    { defence: firstDefence, attack: secondAttack },
    { defence: secondDefence, attack: firstAttack },
  ];
}

const beats = (team, other) =>
  team.defence > other.attack && team.attack > other.defence;

const first = readTeams();
const second = readTeams();
const isFirst = first.some((team) =>
  second.every((other) => beats(team, other)),
);
const isSecond = first.every((team) =>
  second.some((other) => beats(other, team)),
);

console.log(isFirst ? "Team 1" : isSecond ? "Team 2" : "Draw");
