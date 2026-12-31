use shared::{read_ints, read_pair};
use std::collections::VecDeque;

const FAR: i64 = 1_000_000_000;

struct Arc {
    from: usize,
    to: usize,
    room: i64,
    cost: i64,
    is_square: bool,
    flow: i64,
}

impl Arc {
    /// The price of one more person along the arc, or of one less on the way back.
    fn price(&self, is_back: bool) -> i64 {
        let sign = if is_back { -1 } else { 1 };

        if self.is_square {
            self.cost * (2 * sign * self.flow + 1)
        } else {
            self.cost * sign
        }
    }
}

struct Network {
    arcs: Vec<Arc>,
    near: Vec<Vec<usize>>,
}

impl Network {
    fn connect(&mut self, from: usize, to: usize, room: i64, cost: i64, is_square: bool) {
        self.near[from].push(self.arcs.len());
        self.near[to].push(self.arcs.len());
        self.arcs.push(Arc { from, to, room, cost, is_square, flow: 0 });
    }

    /// Sends one more person in the cheapest way.
    fn send(&mut self, source: usize, sink: usize) -> i64 {
        let mut costs = vec![FAR; self.near.len()];
        let mut through = vec![0; self.near.len()];
        let mut is_queued = vec![false; self.near.len()];
        let mut queue = VecDeque::from([source]);
        costs[source] = 0;

        while let Some(node) = queue.pop_front() {
            is_queued[node] = false;

            for &index in &self.near[node] {
                let arc = &self.arcs[index];
                let is_back = arc.to == node;

                if arc.flow == if is_back { 0 } else { arc.room } {
                    continue;
                }

                let goal = if is_back { arc.from } else { arc.to };
                let cost = costs[node] + arc.price(is_back);

                if cost < costs[goal] {
                    costs[goal] = cost;
                    through[goal] = index;

                    if !is_queued[goal] {
                        is_queued[goal] = true;
                        queue.push_back(goal);
                    }
                }
            }
        }

        let mut node = sink;

        while node != source {
            let arc = &mut self.arcs[through[node]];
            let is_forward = arc.to == node;
            arc.flow += if is_forward { 1 } else { -1 };
            node = if is_forward { arc.from } else { arc.to };
        }

        costs[sink]
    }
}

fn main() {
    let limits = read_ints();
    let [crossroads, streets, people, waiting, crowd] = limits[..] else { return };
    let homes = read_ints();
    let time = (crossroads + people + 1) as usize;
    let source = crossroads as usize * time;
    let sink = source + 1;
    let mut network = Network { arcs: vec![], near: vec![vec![]; sink + 1] };

    for home in homes {
        network.connect(source, (home - 1) as usize * time, 1, 0, false);
    }

    for moment in 0..time {
        network.connect(moment, sink, people, moment as i64 * waiting, false);

        for node in (moment..source).step_by(time).filter(|_| moment + 1 < time) {
            network.connect(node, node + 1, people, 0, false);
        }
    }

    for _ in 0..streets {
        let (x, y) = read_pair();

        for moment in 0..time - 1 {
            let first = (x - 1) as usize * time + moment;
            let second = (y - 1) as usize * time + moment;
            network.connect(first, second + 1, people, crowd, true);
            network.connect(second, first + 1, people, crowd, true);
        }
    }

    println!("{}", (0..people).map(|_| network.send(source, sink)).sum::<i64>());
}
