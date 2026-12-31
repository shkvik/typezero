use shared::{read_pair, read_text};
use std::collections::HashMap;

const MODULO: i64 = 998_244_353;

type Matrix = Vec<Vec<i64>>;

#[derive(Default, Clone)]
struct Node {
    goals: [Option<usize>; 26],
    is_end: bool,
}

/// The pairs of nodes that can be reached; a pair is kept with the smaller node first.
#[derive(Default)]
struct States {
    places: HashMap<(usize, usize), usize>,
    list: Vec<(usize, usize)>,
}

impl States {
    fn place_of(&mut self, one: usize, other: usize) -> usize {
        let pair = (one.min(other), one.max(other));

        if let Some(place) = self.places.get(&pair) {
            return *place;
        }

        self.places.insert(pair, self.list.len());
        self.list.push(pair);
        self.list.len() - 1
    }
}

fn read_tree(count: i64) -> Vec<Node> {
    let mut nodes = vec![Node::default()];

    for _ in 0..count {
        let mut node = 0;

        for letter in read_text().bytes() {
            let place = (letter - b'a') as usize;
            node = match nodes[node].goals[place] {
                Some(next) => next,
                None => {
                    let next = nodes.len();
                    nodes[node].goals[place] = Some(next);
                    nodes.push(Node::default());
                    next
                }
            };
        }

        nodes[node].is_end = true;
    }

    nodes
}

fn squared(matrix: &Matrix) -> Matrix {
    let size = matrix.len();
    let mut result = vec![vec![0; size]; size];

    for row in 0..size {
        for middle in 0..size {
            let value = matrix[row][middle];

            if value == 0 {
                continue;
            }

            for column in 0..size {
                result[row][column] = (result[row][column] + value * matrix[middle][column]) % MODULO;
            }
        }
    }

    result
}

fn main() {
    let (count, length) = read_pair();
    let nodes = read_tree(count);
    let mut states = States::default();
    let mut edges = Vec::new();
    let mut head = 0;
    states.place_of(0, 0);

    while head < states.list.len() {
        let (one, other) = states.list[head];

        for letter in 0..26 {
            let (Some(one), Some(other)) = (nodes[one].goals[letter], nodes[other].goals[letter]) else {
                continue;
            };

            edges.push((head, states.place_of(one, other)));

            if nodes[one].is_end {
                edges.push((head, states.place_of(0, other)));
            }
            if nodes[other].is_end {
                edges.push((head, states.place_of(one, 0)));
            }
            if nodes[one].is_end && nodes[other].is_end {
                edges.push((head, 0));
            }
        }

        head += 1;
    }

    let size = states.list.len();
    let mut square = vec![vec![0; size]; size];
    let mut row = vec![0; size];
    row[0] = 1;

    for (from, to) in edges {
        square[from][to] += 1;
    }

    let mut left = length;

    while left > 0 {
        if left % 2 == 1 {
            let mut next = vec![0; size];

            for from in 0..size {
                for to in 0..size {
                    next[to] = (next[to] + row[from] * square[from][to]) % MODULO;
                }
            }

            row = next;
        }
        if left > 1 {
            square = squared(&square);
        }

        left /= 2;
    }

    println!("{}", row[0]);
}
