use shared::read_ints;

const NEAR: f64 = 1e-7;

#[derive(Clone, Copy)]
struct Point {
    x: f64,
    y: f64,
}

type Body = Vec<Point>;

fn squared(a: Point, b: Point) -> f64 {
    (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)
}

/// A point after one side is laid on another; the sign says if the figure is turned over.
fn moved(point: Point, side: [Point; 2], goal: [Point; 2], sign: f64) -> Point {
    let (x, y) = (point.x - side[0].x, point.y - side[0].y);
    let (side_x, side_y) = (side[1].x - side[0].x, side[1].y - side[0].y);
    let (new_x, new_y) = (goal[1].x - goal[0].x, goal[1].y - goal[0].y);
    let length = side_x * side_x + side_y * side_y;
    let along = (x * side_x + y * side_y) / length;
    let aside = sign * (y * side_x - x * side_y) / length;
    Point { x: goal[0].x + along * new_x - aside * new_y, y: goal[0].y + along * new_y + aside * new_x }
}

fn joined(points: &[Point], extra: &[Point]) -> Body {
    let mut result = points.to_vec();

    for point in extra {
        if !result.iter().any(|other| squared(*other, *point) < NEAR) {
            result.push(*point);
        }
    }

    result
}

/// All the ways to join a body to some points by two of them.
fn attached(points: &[Point], body: &[Point]) -> Vec<Body> {
    let mut found = Vec::new();

    for from in points {
        for to in points {
            let length = squared(*from, *to);

            for (index, start) in body.iter().enumerate() {
                for end in &body[index + 1..] {
                    if length < NEAR || (length - squared(*start, *end)).abs() >= NEAR {
                        continue;
                    }

                    for sign in [1.0, -1.0] {
                        let place = |point: &Point| moved(*point, [*start, *end], [*from, *to], sign);
                        found.push(joined(points, &body.iter().map(place).collect::<Body>()));
                    }
                }
            }
        }
    }

    found
}

fn smallest(bodies: &[Body]) -> usize {
    bodies.iter().map(|body| body.len()).min().unwrap_or(9)
}

/// The fewest points if the others are joined one after another in the given order.
fn chain(points: &[Point], others: &[&Body]) -> usize {
    let Some((first, rest)) = others.split_first() else {
        return points.len();
    };

    attached(points, first).iter().map(|body| chain(body, rest)).min().unwrap_or(9)
}

/// If some distances of the bodies, one of each, can make a closed line.
fn can_close(bodies: &[&Body], sides: &mut Vec<f64>) -> bool {
    let Some((first, rest)) = bodies.split_first() else {
        let sum: f64 = sides.iter().sum();

        return sides.iter().all(|side| 2.0 * side <= sum + NEAR);
    };

    for (index, from) in first.iter().enumerate() {
        for to in &first[index + 1..] {
            sides.push(squared(*from, *to).sqrt());
            let is_closed = can_close(rest, sides);
            sides.pop();

            if is_closed {
                return true;
            }
        }
    }

    false
}

fn best_of_three(ships: [&Body; 3]) -> usize {
    let mut best = if can_close(&ships, &mut Vec::new()) { 6 } else { 7 };

    for last in 0..3 {
        let (one, other) = (ships[(last + 1) % 3], ships[(last + 2) % 3]);
        best = best.min(smallest(&attached(one, other)) + 2);
        best = best.min(chain(one, &[other, ships[last]]));
    }

    best
}

fn two_bodies(one: [&Body; 2], other: [&Body; 2]) -> usize {
    let others = attached(other[0], other[1]);
    let mut best = 9;

    for body in attached(one[0], one[1]) {
        if can_close(&[&body, other[0], other[1]], &mut Vec::new()) {
            best = best.min(body.len() + 3);
        }

        for own in &others {
            best = best.min(body.len() + own.len() - 1).min(smallest(&attached(&body, own)));
        }
    }

    best
}

/// The places of the third corner, if a side of a ship is laid on the goal.
fn tops(ship: &Body, side: usize, goal: [Point; 2]) -> Vec<Point> {
    let own = [ship[side], ship[(side + 1) % 3]];
    let top = ship[(side + 2) % 3];
    let back = [goal[1], goal[0]];
    vec![
        moved(top, own, goal, 1.0),
        moved(top, own, back, 1.0),
        moved(top, own, goal, -1.0),
        moved(top, own, back, -1.0),
    ]
}

/// Three ships stand around a triangle of their sides, the last one is joined to them.
fn ring(ships: [&Body; 3], last: &Body) -> usize {
    let mut best = 9;

    for code in 0..27 {
        let sides = [code % 3, code / 3 % 3, code / 9];
        let [a, b, c] =
            [0, 1, 2].map(|index| squared(ships[index][sides[index]], ships[index][(sides[index] + 1) % 3]));
        let lengths = [a.sqrt(), b.sqrt(), c.sqrt()];

        if lengths.iter().any(|length| 2.0 * length > lengths.iter().sum::<f64>() + NEAR) {
            continue;
        }

        let x = (a + c - b) / (2.0 * lengths[0]);
        let p = Point { x: 0.0, y: 0.0 };
        let q = Point { x: lengths[0], y: 0.0 };
        let r = Point { x, y: (c - x * x).max(0.0).sqrt() };

        for first in tops(ships[0], sides[0], [p, q]) {
            for second in tops(ships[1], sides[1], [q, r]) {
                for third in tops(ships[2], sides[2], [r, p]) {
                    let corners = joined(&[p, q, r], &[first, second, third]);
                    best = best.min(smallest(&attached(&corners, last)));
                }
            }
        }
    }

    best
}

fn main() {
    let mut ships: Vec<Body> = Vec::new();

    for _ in 0..4 {
        let numbers = read_ints();
        ships.push(numbers.chunks(2).map(|pair| Point { x: pair[0] as f64, y: pair[1] as f64 }).collect());
    }

    let all: Vec<&Body> = ships.iter().collect();
    let mut best = if can_close(&all, &mut Vec::new()) { 8 } else { 9 };

    for first in 0..4 {
        let [a, b, c] = [1, 2, 3].map(|step| all[(first + step) % 4]);
        best = best.min(best_of_three([a, b, c]) + 2).min(ring([a, b, c], all[first]));

        for second in first + 1..4 {
            let rest: Vec<&Body> =
                (0..4).filter(|index| *index != first && *index != second).map(|index| all[index]).collect();
            best = best.min(chain(all[first], &[all[second], rest[0], rest[1]]));
            best = best.min(chain(all[first], &[all[second], rest[1], rest[0]]));
            best = best.min(two_bodies([all[first], all[second]], [rest[0], rest[1]]));
        }
    }

    println!("{best}");
}
