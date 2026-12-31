import { readText, readTriple } from "../../shared/shared.js";

const kFar = 1000000;
const [wagons, start, controller] = readTriple();
const isToHead = readText() === "to head";
const states = [...readText()];
const places = [controller];

function main() {
  let place = controller;
  let step = isToHead ? -1 : 1;

  for (let minute = 0; minute < states.length; minute++) {
    place += step;
    places.push(place);

    if (place === 1 || place === wagons) {
      step = -step;
    }
  }

  let latest = new Array(wagons + 2).fill(kFar);

  for (let minute = states.length - 1; minute >= 0; minute--) {
    const before = places[minute];
    const after = places[minute + 1];
    const next = new Array(wagons + 2).fill(0);

    for (let own = 1; own <= wagons; own++) {
      let best = 0;

      if (states[minute] === "1") {
        for (let goal = 1; goal <= wagons; goal++) {
          if (goal !== after) {
            best = Math.max(best, latest[goal]);
          }
        }

        if (minute === states.length - 1) {
          best = kFar;
        }
      } else {
        for (
          let goal = Math.max(1, own - 1);
          goal <= Math.min(wagons, own + 1);
          goal++
        ) {
          const isCaught = goal === before || goal === after;

          best = Math.max(best, isCaught ? minute + 1 : latest[goal]);
        }
      }

      next[own] = best;
    }

    latest = next;
  }

  const caught = latest[start];

  console.log(caught === kFar ? "Stowaway" : `Controller ${caught}`);
}

main();
