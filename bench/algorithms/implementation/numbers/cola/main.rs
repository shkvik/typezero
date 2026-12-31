use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (liters, halves, ones, twos) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut ways = 0;

    for two in 0..=twos.min(liters / 2) {
        let rest = liters - 2 * two;
        let least = (rest - halves / 2).max(0);
        ways += (ones.min(rest) - least + 1).max(0);
    }

    println!("{ways}");
}
