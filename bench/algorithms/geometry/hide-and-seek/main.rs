use shared::read_ints;

const NEAR: f64 = 1e-8;

#[derive(Clone, Copy)]
struct Point {
    x: f64,
    y: f64,
}

struct Line {
    from: Point,
    to: Point,
}

fn point_of(numbers: &[i64]) -> Point {
    Point { x: numbers[0] as f64, y: numbers[1] as f64 }
}

fn cross(from: Point, to: Point, point: Point) -> f64 {
    (to.x - from.x) * (point.y - from.y) - (to.y - from.y) * (point.x - from.x)
}

fn side(from: Point, to: Point, point: Point) -> i64 {
    let value = cross(from, to, point);
    (value >= NEAR) as i64 - (value <= -NEAR) as i64
}

/// If a point is inside of the box of two others.
fn is_between(point: Point, one: Point, other: Point) -> bool {
    let fits =
        |value: f64, one: f64, other: f64| value >= one.min(other) - NEAR && value <= one.max(other) + NEAR;
    fits(point.x, one.x, other.x) && fits(point.y, one.y, other.y)
}

fn is_crossed(from: Point, to: Point, line: &Line) -> bool {
    let (first, second) = (side(from, to, line.from), side(from, to, line.to));

    if first == 0 && second == 0 {
        return is_between(line.from, from, to)
            || is_between(line.to, from, to)
            || is_between(from, line.from, line.to);
    }

    first * second <= 0 && side(line.from, line.to, from) * side(line.from, line.to, to) <= 0
}

fn can_see(victor: Point, peter: Point, wall: &Line, mirror: &Line) -> bool {
    let (first, second) = (side(mirror.from, mirror.to, victor), side(mirror.from, mirror.to, peter));
    let is_on_line = first == 0 && second == 0;

    if !is_crossed(victor, peter, wall) && (is_on_line || !is_crossed(victor, peter, mirror)) {
        return true;
    }
    if first == 0 || first != second {
        return false;
    }

    let (wide, high) = (mirror.to.x - mirror.from.x, mirror.to.y - mirror.from.y);
    let along = |point: Point| {
        ((point.x - mirror.from.x) * wide + (point.y - mirror.from.y) * high) / (wide * wide + high * high)
    };

    let own = cross(mirror.from, mirror.to, victor).abs();
    let other = cross(mirror.from, mirror.to, peter).abs();
    let place = (along(victor) * other + along(peter) * own) / (own + other);
    let middle = Point { x: mirror.from.x + wide * place, y: mirror.from.y + high * place };
    let is_inside = place >= -NEAR && place <= 1.0 + NEAR;
    is_inside && !is_crossed(victor, middle, wall) && !is_crossed(peter, middle, wall)
}

fn main() {
    let victor = point_of(&read_ints());
    let peter = point_of(&read_ints());
    let [wall, mirror] =
        [read_ints(), read_ints()].map(|ends| Line { from: point_of(&ends), to: point_of(&ends[2..]) });
    println!("{}", if can_see(victor, peter, &wall, &mirror) { "YES" } else { "NO" });
}
