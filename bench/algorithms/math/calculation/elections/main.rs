use shared::{read_int, read_ints};

fn main() {
    let students = read_int();
    let votes = read_ints();
    let total: i64 = votes.iter().sum();
    let most = votes.iter().max().unwrap();
    println!("{}", (2 * total / students + 1).max(*most));
}
