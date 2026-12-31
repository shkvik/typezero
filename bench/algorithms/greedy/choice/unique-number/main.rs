use shared::read_int;

fn smallest_with(sum: i64) -> i64 {
    let mut left = sum;
    let mut number = 0;
    let mut unit = 1;

    for digit in (1..=9).rev() {
        let taken = left.min(digit);
        number += taken * unit;
        left -= taken;
        unit *= 10;

        if left == 0 {
            return number;
        }
    }

    -1
}

fn main() {
    for _ in 0..read_int() {
        println!("{}", smallest_with(read_int()));
    }
}
