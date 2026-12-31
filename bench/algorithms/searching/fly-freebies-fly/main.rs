use shared::{read_int, read_ints};

fn main() {
    read_int();
    let times = read_ints();
    let span = read_int();
    let counts =
        times.iter().map(|start| times.iter().filter(|time| (*start..=start + span).contains(time)).count());
    println!("{}", counts.max().unwrap());
}
