use shared::read_int;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let number = read_int();
    let mut sum = 0;

    for base in 2..number {
        let mut rest = number;

        while rest > 0 {
            sum += rest % base;
            rest /= base;
        }
    }

    let divisor = common(sum, number - 2);
    println!("{}/{}", sum / divisor, (number - 2) / divisor);
}
