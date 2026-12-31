use shared::{read_int, read_ints};

fn main() {
    read_int();
    let (mut sum, mut decider) = (0, 0);

    for slice in read_ints().iter().rev() {
        decider = decider.max(slice + sum - decider);
        sum += slice;
    }

    println!("{} {decider}", sum - decider);
}
