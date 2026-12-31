use shared::read_int;

fn main() {
    let mut left = read_int();
    let mut sum = left;
    let mut factor = 2;

    while left > 1 {
        if factor * factor > left {
            sum += 1;
            break;
        }
        if left % factor == 0 {
            left /= factor;
            sum += left;
        } else {
            factor += 1;
        }
    }

    println!("{sum}");
}
