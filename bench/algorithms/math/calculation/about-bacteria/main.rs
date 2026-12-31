use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (factor, extra, seconds, start) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut bacteria = 1;
    let mut skipped = 0;

    while skipped < seconds && bacteria * factor + extra <= start {
        bacteria = bacteria * factor + extra;
        skipped += 1;
    }

    println!("{}", seconds - skipped);
}
