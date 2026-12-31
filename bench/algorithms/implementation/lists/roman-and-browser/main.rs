use shared::{read_ints, read_pair};

fn main() {
    let (_, step) = read_pair();
    let tabs = read_ints();
    let left_from = |start: i64| -> i64 {
        tabs.iter().zip(0..).filter(|(_, index)| index % step != start).map(|(tab, _)| tab).sum()
    };

    println!("{}", (0..step).map(|start| left_from(start).abs()).max().unwrap());
}
