use shared::read_ints;

/// The greatest common divisor with the factors that give it.
fn bezout(a: i64, b: i64) -> (i64, i64, i64) {
    if b == 0 {
        return (a, 1, 0);
    }

    let (divisor, x, y) = bezout(b, a % b);
    (divisor, y, x - a / b * y)
}

/// The pocket where a ball that goes up and to the right comes, if there is one.
fn pocket(n: i64, m: i64, x: i64, y: i64) -> Option<(i64, i64)> {
    let (divisor, inverse, _) = bezout(n, m);

    if (x - y) % divisor != 0 {
        return None;
    }

    let cycle = m / divisor;
    let mut turns = inverse.rem_euclid(cycle) * ((x - y) / divisor).rem_euclid(cycle) % cycle;

    if turns * n <= x {
        turns += cycle;
    }

    let sides = (turns * n - x + y) / m;
    Some((turns % 2 * n, sides % 2 * m))
}

fn main() {
    let numbers = read_ints();
    let (n, m, x, y) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let (is_right, is_up) = (numbers[4] > 0, numbers[5] > 0);
    let turned = |is_forward: bool, size: i64, place: i64| if is_forward { place } else { size - place };
    let end = if numbers[4] == 0 {
        (x == 0 || x == n).then_some((x, turned(is_up, m, m)))
    } else if numbers[5] == 0 {
        (y == 0 || y == m).then_some((turned(is_right, n, n), y))
    } else {
        let place = pocket(n, m, turned(is_right, n, x), turned(is_up, m, y));
        place.map(|(end_x, end_y)| (turned(is_right, n, end_x), turned(is_up, m, end_y)))
    };

    match end {
        Some((end_x, end_y)) => println!("{end_x} {end_y}"),
        None => println!("-1"),
    }
}
