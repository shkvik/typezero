use shared::{read_int, read_ints, Factorials};
use std::collections::HashSet;

const MODULO: i64 = 1_000_000_007;

fn divides(one: i64, other: i64) -> bool {
    one != other && other % one == 0
}

fn component(labels: &[i64], start: i64) -> Vec<i64> {
    let mut found = vec![start];
    let mut head = 0;

    while head < found.len() {
        let label = found[head];

        for other in labels {
            if (divides(label, *other) || divides(*other, label)) && !found.contains(other) {
                found.push(*other);
            }
        }

        head += 1;
    }

    found
}

/// The orders to put all the boxes into piles; a mask has the sources that a box can go to.
fn piles(masks: &[usize], sources: usize) -> i64 {
    let full = (1 << sources) - 1;
    let size = masks.len();
    let mut ways = vec![vec![0; size + 1]; full + 1];

    for mask in masks {
        ways[*mask][1] += 1;
    }

    for seen in 1..=full {
        let inside = masks.iter().filter(|mask| **mask & seen == **mask).count();
        let is_partly = |mask: &&usize| **mask & seen != 0 && **mask & seen != **mask;
        let outside: Vec<usize> = masks.iter().filter(is_partly).copied().collect();

        for taken in 1..size {
            let count = ways[seen][taken] % MODULO;

            if count == 0 {
                continue;
            }
            if inside > taken {
                ways[seen][taken + 1] += count * (inside - taken) as i64 % MODULO;
            }

            for mask in &outside {
                ways[seen | mask][taken + 1] += count;
            }
        }
    }

    ways[full][size] % MODULO
}

fn main() {
    read_int();
    let labels = read_ints();
    let factorials = Factorials::new(100, MODULO);
    let mut visited: HashSet<i64> = HashSet::new();
    let mut total = 0;
    let mut answer = 1;

    for label in &labels {
        if visited.contains(label) {
            continue;
        }

        let boxes = component(&labels, *label);
        visited.extend(&boxes);
        let is_source = |own: &i64| !boxes.iter().any(|other| divides(*other, *own));
        let sources: Vec<i64> = boxes.iter().copied().filter(is_source).collect();
        let mask_of = |own: &i64| {
            sources.iter().enumerate().map(|(index, source)| (divides(*source, *own) as usize) << index).sum()
        };

        let masks: Vec<usize> = boxes.iter().filter(|own| !is_source(own)).map(mask_of).collect();

        if masks.len() < 2 {
            continue;
        }

        let moves = masks.len() as i64 - 1;
        total += moves;
        answer = answer * piles(&masks, sources.len()) % MODULO * factorials.choose(total, moves) % MODULO;
    }

    println!("{answer}");
}
