use shared::{read_ints, read_pair};

fn main() {
    let (_, period) = read_pair();
    let values = read_ints();
    let changes = |start: usize| {
        let group: Vec<&i64> = values.iter().skip(start).step_by(period as usize).collect();
        let ones = group.iter().filter(|value| ***value == 1).count();
        ones.min(group.len() - ones)
    };

    println!("{}", (0..period as usize).map(changes).sum::<usize>());
}
