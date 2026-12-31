import { readInt, readInts, readText } from "../../../shared/shared.js";

class Network {
  constructor(size) {
    this.edges = [];
    this.near = Array.from({ length: size }, () => []);
  }

  connect(from, to, room, cost) {
    this.near[from].push(this.edges.length);
    this.edges.push({ to, room, cost });
    this.near[to].push(this.edges.length);
    this.edges.push({ to: from, room: 0, cost: -cost });
  }

  /** The least cost of the largest flow. */
  cheapest(source, sink) {
    let total = 0;

    while (true) {
      const costs = new Array(this.near.length).fill(Infinity);
      const through = [];
      const queue = [source];

      costs[source] = 0;

      for (const vertex of queue) {
        for (const index of this.near[vertex]) {
          const edge = this.edges[index];
          const cost = costs[vertex] + edge.cost;

          if (edge.room > 0 && cost < costs[edge.to]) {
            costs[edge.to] = cost;
            through[edge.to] = index;
            queue.push(edge.to);
          }
        }
      }

      if (costs[sink] === Infinity) {
        return total;
      }

      total += costs[sink];

      for (let vertex = sink; vertex !== source; ) {
        const index = through[vertex];

        this.edges[index].room--;
        this.edges[index ^ 1].room++;
        vertex = this.edges[index ^ 1].to;
      }
    }
  }
}

const size = readInt();
const text = readText();
const beauty = readInts();
const half = size / 2;
const source = half + 26;
const sink = half + 27;
const network = new Network(half + 28);

for (const [letter, own] of [..."abcdefghijklmnopqrstuvwxyz"].entries()) {
  network.connect(source, letter, text.split(own).length - 1, 0);

  for (let pair = 0; pair < half; pair++) {
    const gains = [pair, size - 1 - pair].map((place) => (text[place] === own ? beauty[place] : 0));

    network.connect(letter, 26 + pair, 1, -Math.max(...gains));
  }
}

for (let pair = 0; pair < half; pair++) {
  network.connect(26 + pair, sink, 2, 0);
}

console.log(-network.cheapest(source, sink));
