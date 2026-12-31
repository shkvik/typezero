use shared::read_int;

fn main() {
    let number = read_int();
    let mut rest = number;
    let mut product = 1;
    let mut counts = Vec::new();
    let mut factor = 2;

    while factor <= rest {
        let mut count = 0;

        while rest % factor == 0 {
            rest /= factor;
            count += 1;
        }
        if count > 0 {
            product *= factor;
            counts.push(count);
        }

        factor += 1;
    }

    let mut steps = 0;
    let mut whole = 1;

    while whole < counts.iter().copied().max().unwrap_or(0) {
        whole *= 2;
        steps += 1;
    }
    if counts.iter().any(|count| *count < whole) {
        steps += 1;
    }

    println!("{product} {steps}");
}
