use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut coins = read_ints();
    coins.sort();
    let all: i64 = coins.iter().sum();
    let mut own = 0;
    let mut taken = 0;

    while 2 * own <= all {
        own += coins.pop().unwrap();
        taken += 1;
    }

    println!("{taken}");
}
