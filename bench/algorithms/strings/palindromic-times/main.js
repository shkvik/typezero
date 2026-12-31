import { readText } from "../../shared/shared.js";

const [hours = 0, minutes = 0] = readText()
  .split(":")
  .map((part) => Number(part));

function main() {
  let time = hours * 60 + minutes;

  while (true) {
    time = (time + 1) % 1440;

    const hour = Math.trunc(time / 60);
    const minute = time % 60;

    if (
      Math.trunc(hour / 10) === minute % 10 &&
      hour % 10 === Math.trunc(minute / 10)
    ) {
      const pad = (value) => String(value).padStart(2, "0");

      console.log(`${pad(hour)}:${pad(minute)}`);
      break;
    }
  }
}

main();
