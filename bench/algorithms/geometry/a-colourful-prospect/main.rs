use shared::{read_int, read_triple};

#[derive(Clone, Copy)]
struct Circle {
    x: i64,
    y: i64,
    radius: i64,
}

type Point = (f64, f64);

fn meeting(one: Circle, other: Circle) -> Vec<Point> {
    let (x, y) = (other.x - one.x, other.y - one.y);
    let square = x * x + y * y;
    let sum = one.radius + other.radius;
    let difference = one.radius - other.radius;

    if square == 0 || square > sum * sum || square < difference * difference {
        return Vec::new();
    }

    let own = one.radius * one.radius;
    let along = (square + own - other.radius * other.radius) as f64 / (2 * square) as f64;
    let (wide, high) = (x as f64, y as f64);
    let middle = (one.x as f64 + along * wide, one.y as f64 + along * high);

    if square == sum * sum || square == difference * difference {
        return vec![middle];
    }

    let aside = (own as f64 / square as f64 - along * along).max(0.0).sqrt();
    vec![
        (middle.0 - aside * high, middle.1 + aside * wide),
        (middle.0 + aside * high, middle.1 - aside * wide),
    ]
}

fn collect(points: &mut Vec<Point>, more: &[Point]) {
    for point in more {
        if !points.iter().any(|other| (other.0 - point.0).abs() + (other.1 - point.1).abs() < 1e-7) {
            points.push(*point);
        }
    }
}

fn main() {
    let mut circles = Vec::new();

    for _ in 0..read_int() {
        let (x, y, radius) = read_triple();
        circles.push(Circle { x, y, radius });
    }

    let mut all = Vec::new();
    let mut parts: Vec<usize> = (0..circles.len()).collect();
    let mut arcs = 0;

    for (index, circle) in circles.iter().enumerate() {
        let mut own = Vec::new();

        for (other, neighbour) in circles.iter().enumerate().filter(|(other, _)| *other != index) {
            let points = meeting(*circle, *neighbour);
            collect(&mut own, &points);

            if !points.is_empty() {
                let (from, to) = (parts[index], parts[other]);

                for part in &mut parts {
                    *part = if *part == from { to } else { *part };
                }
            }
        }

        arcs += own.len();
        collect(&mut all, &own);
    }

    parts.sort();
    parts.dedup();
    println!("{}", arcs + parts.len() + 1 - all.len());
}
