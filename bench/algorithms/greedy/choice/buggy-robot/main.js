import { readText } from "../../../shared/shared.js";

readText();

const commands = readText();

function count(command) {
  return commands.split(command).length - 1;
}

const sideways = Math.min(count("L"), count("R"));
const upright = Math.min(count("U"), count("D"));

console.log(2 * (sideways + upright));
