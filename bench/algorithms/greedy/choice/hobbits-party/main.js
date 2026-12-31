import { readInt } from "../../../shared/shared.js";

const hobbits = readInt();

function main() {
  let days = 1;

  while (Math.trunc((days * (days + 1)) / 2) <= hobbits) {
    days++;
  }

  const guests = [];

  for (let day = 0; day < days; day++) {
    guests.push([]);
  }

  let hobbit = 1;

  for (let first = 0; first < days; first++) {
    for (let second = first + 1; second < days; second++) {
      guests[first]?.push(hobbit);
      guests[second]?.push(hobbit);
      hobbit++;
    }
  }

  console.log(days);

  for (const list of guests) {
    console.log(list.join(" "));
  }
}

main();
