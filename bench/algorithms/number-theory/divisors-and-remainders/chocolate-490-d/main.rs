use shared::read_pair;

type Bar = [i64; 2];

fn times(bar: &Bar, factor: i64) -> i64 {
    let mut total = 0;

    for side in bar {
        let mut left = *side;

        while left % factor == 0 {
            left /= factor;
            total += 1;
        }
    }

    total
}

fn rest(bar: &Bar) -> i64 {
    let mut area = bar[0] * bar[1];

    for factor in [2, 3] {
        while area % factor == 0 {
            area /= factor;
        }
    }

    area
}

fn reduce(bar: &mut Bar, factor: i64) {
    let side = if bar[0] % factor == 0 { 0 } else { 1 };
    bar[side] = bar[side] / factor * (factor - 1);
}

fn main() {
    let mut first: Bar = read_pair().into();
    let mut second: Bar = read_pair().into();

    if rest(&first) != rest(&second) {
        println!("-1");

        return;
    }

    let mut minutes = 0;

    for factor in [3, 2] {
        while times(&first, factor) > times(&second, factor) {
            reduce(&mut first, factor);
            minutes += 1;
        }

        while times(&second, factor) > times(&first, factor) {
            reduce(&mut second, factor);
            minutes += 1;
        }
    }

    println!("{minutes}\n{} {}\n{} {}", first[0], first[1], second[0], second[1]);
}
