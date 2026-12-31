use shared::{read_int, read_ints};

fn main() {
    read_int();
    let days = read_ints();
    let step = days[1] - days[0];
    let is_even = days.windows(2).all(|pair| pair[1] - pair[0] == step);
    println!("{}", days[days.len() - 1] + if is_even { step } else { 0 });
}
