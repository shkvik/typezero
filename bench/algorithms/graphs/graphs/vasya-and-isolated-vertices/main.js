import { readPair } from "../../../shared/shared.js";

function busyFor(edges) {
  let vertices = 0;

  while (Math.trunc((vertices * (vertices - 1)) / 2) < edges) {
    vertices += 1;
  }

  return vertices;
}

const [vertices, edges] = readPair();

console.log(Math.max(0, vertices - 2 * edges), vertices - busyFor(edges));
