use shared::{read_int, read_ints};

fn main() {
    read_int();
    let holds = read_ints();
    let difficulties = (1..holds.len() - 1).map(|removed| {
        let mut kept = holds.clone();
        kept.remove(removed);
        kept.windows(2).map(|pair| pair[1] - pair[0]).max().unwrap()
    });

    println!("{}", difficulties.min().unwrap());
}
