use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut totals = [(0, "chest"), (0, "biceps"), (0, "back")];

    for (index, times) in read_ints().iter().enumerate() {
        totals[index % 3].0 += times;
    }

    println!("{}", totals.iter().max().unwrap().1);
}
