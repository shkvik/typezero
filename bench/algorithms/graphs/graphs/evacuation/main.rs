use shared::{read_pair, read_text};
use std::collections::VecDeque;

const FAR: i64 = 1000;
const NONE: usize = usize::MAX;

struct Laboratory {
    size: usize,
    people: Vec<u8>,
}

impl Laboratory {
    fn near(&self, cell: usize) -> Vec<usize> {
        let (row, column) = (cell / self.size, cell % self.size);
        let mut list = Vec::new();

        if row > 0 {
            list.push(cell - self.size);
        }
        if row + 1 < self.size {
            list.push(cell + self.size);
        }
        if column > 0 {
            list.push(cell - 1);
        }
        if column + 1 < self.size {
            list.push(cell + 1);
        }

        list.retain(|other| self.people[*other].is_ascii_digit());
        list
    }

    /// When the danger comes to each cell.
    fn infected(&self) -> Vec<i64> {
        let start = self.people.iter().position(|letter| *letter == b'Z').unwrap();
        let mut times = vec![FAR; self.people.len()];
        let mut queue = VecDeque::from([start]);
        times[start] = 0;

        while let Some(cell) = queue.pop_front() {
            for next in self.near(cell) {
                if times[next] == FAR {
                    times[next] = times[cell] + 1;
                    queue.push_back(next);
                }
            }
        }

        times
    }

    /// The cells that a person from this one can get to alive.
    fn reachable(&self, start: usize, time: i64, infected: &[i64]) -> Vec<usize> {
        let mut steps = vec![FAR; self.people.len()];
        let mut queue = vec![start];
        let mut head = 0;
        steps[start] = 0;

        while head < queue.len() {
            let cell = queue[head];
            let step = steps[cell] + 1;
            head += 1;

            if step > time || step > infected[cell] {
                continue;
            }

            for next in self.near(cell) {
                if steps[next] == FAR && step <= infected[next] {
                    steps[next] = step;
                    queue.push(next);
                }
            }
        }

        queue
    }
}

/// People of a cell go to its goals; to take a full one, somebody has to go from it to another.
struct Rescue {
    goals: Vec<Vec<usize>>,
    room: Vec<i64>,
    flows: Vec<Vec<i64>>,
}

impl Rescue {
    fn rescue(&mut self, start: usize) -> bool {
        let cells = self.goals.len();
        let mut from = vec![NONE; cells];
        let mut back = vec![NONE; cells];
        let mut queue = VecDeque::from([start]);
        back[start] = start;

        while let Some(cell) = queue.pop_front() {
            for &goal in &self.goals[cell] {
                if from[goal] != NONE {
                    continue;
                }

                from[goal] = cell;

                if self.room[goal] > 0 {
                    self.room[goal] -= 1;
                    let mut place = goal;

                    loop {
                        let own = from[place];
                        self.flows[own][place] += 1;

                        if own == start {
                            return true;
                        }

                        place = back[own];
                        self.flows[own][place] -= 1;
                    }
                }

                for other in 0..cells {
                    if back[other] == NONE && self.flows[other][goal] > 0 {
                        back[other] = goal;
                        queue.push_back(other);
                    }
                }
            }
        }

        false
    }
}

fn read_field(size: usize) -> Vec<u8> {
    (0..size).flat_map(|_| read_text().into_bytes()).collect()
}

fn count_of(letter: &u8) -> i64 {
    if letter.is_ascii_digit() {
        (letter - b'0') as i64
    } else {
        0
    }
}

fn main() {
    let (size, time) = read_pair();
    let size = size as usize;
    let laboratory = Laboratory { size, people: read_field(size) };
    read_text();
    let room: Vec<i64> = read_field(size).iter().map(count_of).collect();
    let infected = laboratory.infected();
    let cells = size * size;
    let goals = (0..cells)
        .map(|cell| {
            let is_room = laboratory.people[cell].is_ascii_digit();

            if is_room {
                laboratory.reachable(cell, time, &infected)
            } else {
                vec![]
            }
        })
        .collect();
    let mut rescue = Rescue { goals, room, flows: vec![vec![0; cells]; cells] };
    let mut saved = 0;

    for (cell, letter) in laboratory.people.iter().enumerate() {
        let mut left = count_of(letter);

        while left > 0 && rescue.rescue(cell) {
            left -= 1;
            saved += 1;
        }
    }

    println!("{saved}");
}
