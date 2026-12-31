use shared::read_pair;

fn is_outside(value: i64, one: i64, other: i64) -> bool {
    value <= one.min(other) || value >= one.max(other)
}

fn segments(points: &[(i64, i64)]) -> i64 {
    let first = points[0];

    if points.iter().all(|point| point.0 == first.0) || points.iter().all(|point| point.1 == first.1) {
        return 1;
    }

    for index in 0..3 {
        let (one, other, third) = (points[index], points[(index + 1) % 3], points[(index + 2) % 3]);
        if one.0 == other.0 && is_outside(third.1, one.1, other.1)
            || one.1 == other.1 && is_outside(third.0, one.0, other.0)
        {
            return 2;
        }
    }

    3
}

fn main() {
    let points = [read_pair(), read_pair(), read_pair()];
    println!("{}", segments(&points));
}
