use shared::read_pair;

fn main() {
    let (mut first, mut second) = read_pair();
    let mut unit = 1;
    let mut b = 0;

    while first > 0 || second > 0 {
        b += (second % 3 - first % 3 + 3) % 3 * unit;
        first /= 3;
        second /= 3;
        unit *= 3;
    }

    println!("{b}");
}
