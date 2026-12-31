use shared::read_pair;

fn main() {
    let (mut a, mut b) = read_pair();

    while a > 0 && b > 0 {
        if a >= 2 * b {
            a %= 2 * b;
        } else if b >= 2 * a {
            b %= 2 * a;
        } else {
            break;
        }
    }

    println!("{a} {b}");
}
