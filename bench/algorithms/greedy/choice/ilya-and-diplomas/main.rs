use shared::{read_int, read_pair};

fn main() {
    let people = read_int();
    let limits = [read_pair(), read_pair(), read_pair()];
    let mut left = people - limits.iter().map(|limit| limit.0).sum::<i64>();
    let given = limits.map(|(least, most)| {
        let more = left.min(most - least);
        left -= more;
        least + more
    });

    println!("{} {} {}", given[0], given[1], given[2]);
}
