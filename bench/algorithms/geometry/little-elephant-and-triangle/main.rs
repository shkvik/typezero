use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

/// The starts of all the lines along one side that go so many equal steps, by the step.
fn starts(size: i64, step: i64) -> i64 {
    let count = size / step;
    count * (size + 1) - step * count * (count + 1) / 2
}

fn main() {
    let (width, height) = read_pair();
    // The points by the parity of both coordinates: the area of a triangle depends only on it.
    let classes =
        [0, 1, 2, 3].map(|kind| (width + 2 - kind / 2) / 2 * ((height + 2 - kind % 2) / 2) % MODULO);
    let mut total = 0;

    for a in 0..4 {
        for b in 0..4 {
            for c in 0..4 {
                let area = (b / 2 - a / 2) * (c % 2 - a % 2) - (c / 2 - a / 2) * (b % 2 - a % 2);

                if area % 2 == 0 {
                    let pairs = classes[a as usize] * classes[b as usize] % MODULO;
                    total = (total + pairs * classes[c as usize]) % MODULO;
                }
            }
        }
    }

    let most = width.max(height);
    let mut totient: Vec<i64> = (0..=most).collect();
    let mut inside = 0;

    for step in 1..=most {
        for multiple in (2 * step..=most).step_by(step as usize) {
            totient[multiple as usize] -= totient[step as usize];
        }

        let own = totient[step as usize] - (step == 1) as i64;
        let (wide, high) = (starts(width, step), starts(height, step));
        let pairs = 2 * (wide * high % MODULO) + wide * (height + 1) + high * (width + 1);
        inside = (inside + own * (pairs % MODULO)) % MODULO;
    }

    // The triangles on one line are not counted.
    let points = (width + 1) * (height + 1) % MODULO;
    let same = 3 * (points * (points - 1) % MODULO) + points;
    println!("{}", (total - same - 6 * inside).rem_euclid(MODULO));
}
