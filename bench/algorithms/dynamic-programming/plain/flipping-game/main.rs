use shared::{read_int, read_ints};

fn main() {
    read_int();
    let cells = read_ints();
    let mut best = 0;

    for from in 0..cells.len() {
        for to in from..cells.len() {
            let is_one = |index: &usize| (cells[*index] == 1) != (from..=to).contains(index);
            best = best.max((0..cells.len()).filter(is_one).count());
        }
    }

    println!("{best}");
}
