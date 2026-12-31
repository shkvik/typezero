use shared::read_pair;

fn gcd(first: i64, second: i64) -> i64 {
    if second == 0 {
        first
    } else {
        gcd(second, first % second)
    }
}

fn main() {
    let (restaurants, gap) = read_pair();
    let (a, b) = read_pair();
    let circle = restaurants * gap;
    let mut fewest = i64::MAX;
    let mut most = 0;

    for shift in [a + b, a - b, b - a, -a - b] {
        for index in 0..=restaurants {
            let step = shift + index * gap;

            if step > 0 {
                let stops = circle / gcd(step, circle);
                fewest = fewest.min(stops);
                most = most.max(stops);
            }
        }
    }

    println!("{fewest} {most}");
}
