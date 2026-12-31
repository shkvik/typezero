import { readWords } from "../../shared/shared.js";

const teams = [];

function play(name, scored, missed) {
  if (!teams.some((team) => team.name === name)) {
    teams.push({ name, games: 0, points: 0, difference: 0, scored: 0 });
  }

  const team = teams.find((other) => other.name === name);

  if (team !== undefined) {
    team.games++;
    team.points += scored > missed ? 3 : scored === missed ? 1 : 0;
    team.difference += scored - missed;
    team.scored += scored;
  }
}

for (let game = 0; game < 5; game++) {
  const [first = "", second = "", score = ""] = readWords();
  const [one = 0, other = 0] = score.split(":").map((goals) => Number(goals));

  play(first, one, other);
  play(second, other, one);
}

const kOwn = "BERLAND";
const rival =
  teams.find((team) => team.games === 2 && team.name !== kOwn)?.name ?? "";

function isEnough(scored, missed) {
  const results = teams.map((team) => {
    const isOwn = team.name === kOwn;
    const isRival = team.name === rival;
    const change = isOwn ? scored - missed : isRival ? missed - scored : 0;

    return {
      name: team.name,
      points: team.points + (isOwn ? 3 : 0),
      difference: team.difference + change,
      scored: team.scored + (isOwn ? scored : isRival ? missed : 0),
    };
  });

  results.sort((a, b) => {
    if (a.points !== b.points) {
      return b.points - a.points;
    }

    if (a.difference !== b.difference) {
      return b.difference - a.difference;
    }

    if (a.scored !== b.scored) {
      return b.scored - a.scored;
    }

    return a.name < b.name ? -1 : 1;
  });

  return results.slice(0, 2).some((team) => team.name === kOwn);
}

function best() {
  for (let difference = 1; difference <= 60; difference++) {
    for (let missed = 0; missed <= 60; missed++) {
      if (isEnough(missed + difference, missed)) {
        return `${missed + difference}:${missed}`;
      }
    }
  }

  return "IMPOSSIBLE";
}

console.log(best());
