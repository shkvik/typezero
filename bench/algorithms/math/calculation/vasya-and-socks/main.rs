use shared::read_pair;

fn main() {
    let (mut left, step) = read_pair();
    let mut days = 0;

    while left > 0 {
        days += 1;
        left -= 1;

        if days % step == 0 {
            left += 1;
        }
    }

    println!("{days}");
}
