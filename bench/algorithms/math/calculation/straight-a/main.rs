use shared::{read_ints, read_pair};

fn main() {
    let (count, best) = read_pair();
    let sum: i64 = read_ints().iter().sum();
    let mut more = 0;

    while 2 * (sum + more * best) < (2 * best - 1) * (count + more) {
        more += 1;
    }

    println!("{more}");
}
