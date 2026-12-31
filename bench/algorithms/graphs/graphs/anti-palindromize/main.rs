use shared::{read_int, read_ints, read_text};
use std::collections::VecDeque;

const FAR: i64 = 1_000_000_000;

struct Edge {
    to: usize,
    room: i64,
    cost: i64,
}

struct Network {
    edges: Vec<Edge>,
    near: Vec<Vec<usize>>,
}

impl Network {
    fn connect(&mut self, from: usize, to: usize, room: i64, cost: i64) {
        self.near[from].push(self.edges.len());
        self.edges.push(Edge { to, room, cost });
        self.near[to].push(self.edges.len());
        self.edges.push(Edge { to: from, room: 0, cost: -cost });
    }

    /// The least cost of the largest flow.
    fn cheapest(&mut self, source: usize, sink: usize) -> i64 {
        let mut total = 0;

        loop {
            let mut costs = vec![FAR; self.near.len()];
            let mut through = vec![0; self.near.len()];
            let mut queue = VecDeque::from([source]);
            costs[source] = 0;

            while let Some(vertex) = queue.pop_front() {
                for &index in &self.near[vertex] {
                    let edge = &self.edges[index];
                    let cost = costs[vertex] + edge.cost;

                    if edge.room > 0 && cost < costs[edge.to] {
                        costs[edge.to] = cost;
                        through[edge.to] = index;
                        queue.push_back(edge.to);
                    }
                }
            }
            if costs[sink] == FAR {
                return total;
            }

            total += costs[sink];
            let mut vertex = sink;

            while vertex != source {
                let index = through[vertex];
                self.edges[index].room -= 1;
                self.edges[index ^ 1].room += 1;
                vertex = self.edges[index ^ 1].to;
            }
        }
    }
}

fn main() {
    read_int();
    let text = read_text().into_bytes();
    let beauty = read_ints();
    let half = text.len() / 2;
    let (source, sink) = (half + 26, half + 27);
    let mut network = Network { edges: vec![], near: vec![vec![]; half + 28] };

    for letter in 0..26 {
        let own = |place: usize| text[place] == b'a' + letter as u8;
        network.connect(source, letter, (0..text.len()).filter(|place| own(*place)).count() as i64, 0);

        for pair in 0..half {
            let gains = [pair, text.len() - 1 - pair].map(|place| if own(place) { beauty[place] } else { 0 });
            network.connect(letter, 26 + pair, 1, -gains[0].max(gains[1]));
        }
    }

    for pair in 0..half {
        network.connect(26 + pair, sink, 2, 0);
    }

    println!("{}", -network.cheapest(source, sink));
}
