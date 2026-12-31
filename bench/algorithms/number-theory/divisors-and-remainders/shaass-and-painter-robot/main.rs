use shared::{read_pair, read_words};
use std::collections::HashSet;

struct Robot {
    x: i64,
    y: i64,
    dx: i64,
    dy: i64,
}

/// The direction after the walls that the robot stands at.
fn turned(place: i64, size: i64, direction: i64) -> i64 {
    if place == 1 {
        1
    } else if place == size {
        -1
    } else {
        direction
    }
}

fn way(place: i64, size: i64, direction: i64) -> i64 {
    if direction == 1 {
        size - place
    } else {
        place - 1
    }
}

fn paint_used(mut robot: Robot, rows: i64, columns: i64) -> i64 {
    let mut visited = HashSet::new();
    let mut paint = 1;

    for _ in 0..4 * (rows + columns) {
        visited.insert((robot.x, robot.y));

        if visited.len() as i64 == rows + columns - 2 {
            return paint;
        }

        robot.dx = turned(robot.x, rows, robot.dx);
        robot.dy = turned(robot.y, columns, robot.dy);
        let distance = way(robot.x, rows, robot.dx).min(way(robot.y, columns, robot.dy));
        robot.x += robot.dx * distance;
        robot.y += robot.dy * distance;
        paint += distance;
    }

    -1
}

fn main() {
    let (rows, columns) = read_pair();
    let words = read_words();
    let robot = Robot {
        x: words[0].parse().unwrap(),
        y: words[1].parse().unwrap(),
        dx: if words[2].starts_with('U') { -1 } else { 1 },
        dy: if words[2].ends_with('L') { -1 } else { 1 },
    };

    println!("{}", paint_used(robot, rows, columns));
}
