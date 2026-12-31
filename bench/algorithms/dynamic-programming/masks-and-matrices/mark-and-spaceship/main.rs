use shared::read_ints;
use std::collections::HashSet;

/// A point without signs and with its coordinates in order: all the others behave in the same way.
type Point = [i64; 4];

const SMALL: i64 = 7;

fn limit_of(moves: i64) -> i64 {
    moves * (moves + 1) / 2
}

fn sum_of(point: &Point) -> i64 {
    point.iter().sum()
}

/// The points that a move of such a length can come from.
fn neighbours(point: &Point, length: i64) -> Vec<Point> {
    let mut result = Vec::new();

    for place in 0..4 {
        for step in [length, -length] {
            let mut other = *point;
            other[place] = (other[place] + step).abs();
            other.sort();
            result.push(other);
        }
    }

    result
}

fn is_bad(point: &Point, moves: i64, before: &HashSet<Point>) -> bool {
    neighbours(point, moves).iter().all(|other| sum_of(other) > limit_of(moves - 1) || before.contains(other))
}

fn small_points(moves: i64) -> Vec<Point> {
    let limit = limit_of(moves);
    let mut points = Vec::new();

    for a in 0..=limit {
        for b in a..=limit {
            for c in b..=limit {
                for d in c..=limit - a - b - c {
                    if (a + b + c + d) % 2 == limit % 2 {
                        points.push([a, b, c, d]);
                    }
                }
            }
        }
    }

    points
}

/// For each number of moves the near points that can not be reached with it, though their sums are right.
fn bad_sets(most: i64) -> Vec<HashSet<Point>> {
    let mut sets: Vec<HashSet<Point>> = vec![HashSet::new()];

    for moves in 1..=most {
        let before = &sets[moves as usize - 1];
        let points = if moves <= SMALL {
            small_points(moves)
        } else {
            let near = before.iter().flat_map(|point| neighbours(point, moves));
            near.filter(|other| sum_of(other) <= limit_of(moves)).collect()
        };

        sets.push(points.into_iter().filter(|point| is_bad(point, moves, before)).collect());
    }

    sets
}

/// How many points of the box are the same as this one.
fn images(point: &Point, sides: &[i64]) -> i64 {
    let mut seen = HashSet::new();

    for order in 0..256 {
        let places = [order & 3, order >> 2 & 3, order >> 4 & 3, order >> 6];
        let turned = places.map(|place| point[place]);
        let is_whole = (0..4).all(|place| places.contains(&place));

        if is_whole && turned.iter().zip(sides).all(|(size, side)| size <= side) {
            seen.insert(turned);
        }
    }

    seen.len() as i64 * (1 << point.iter().filter(|size| **size > 0).count())
}

fn first_moves(sum: i64, from: i64) -> i64 {
    let mut moves = from;

    while limit_of(moves) < sum || limit_of(moves) % 2 != sum % 2 {
        moves += 1;
    }

    moves
}

fn main() {
    let sides = read_ints();
    let most: i64 = sides.iter().sum();
    let mut counts = vec![1];

    for side in &sides {
        let mut next = vec![0; counts.len() + *side as usize];

        for (sum, count) in counts.iter().enumerate() {
            for size in 0..=*side as usize {
                next[sum + size] += if size == 0 { *count } else { 2 * count };
            }
        }

        counts = next;
    }

    let mut result: i64 = (0..).zip(&counts).map(|(sum, count)| count * first_moves(sum, 0)).sum();
    let sets = bad_sets(first_moves(most, 0) + 12);

    for (moves, points) in (0..).zip(&sets) {
        for point in points {
            let sum = sum_of(point);

            if sum > most || first_moves(sum, 0) != moves {
                continue;
            }

            let count = images(point, &sides);
            let mut real = moves;

            while count > 0 && (real as usize) < sets.len() && sets[real as usize].contains(point) {
                real = first_moves(sum, real + 1);
            }

            result += count * (real - moves);
        }
    }

    println!("{result}");
}
