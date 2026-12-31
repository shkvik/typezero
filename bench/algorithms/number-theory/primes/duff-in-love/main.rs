use shared::read_int;

fn main() {
    let mut left = read_int();
    let mut lovely = 1;
    let mut factor = 2;

    while factor * factor <= left {
        if left % factor == 0 {
            lovely *= factor;
        }

        while left % factor == 0 {
            left /= factor;
        }

        factor += 1;
    }

    println!("{}", lovely * left);
}
