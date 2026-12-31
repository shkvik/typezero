use shared::{read_int, read_ints};

fn is_sorted(mut stacks: Vec<i64>) -> bool {
    while !stacks.is_empty() {
        if stacks.windows(2).any(|pair| (pair[0] - pair[1]).abs() >= 2) {
            return false;
        }

        let highest = *stacks.iter().max().unwrap();
        let place = stacks.iter().position(|height| *height == highest).unwrap();
        stacks.remove(place);
    }

    true
}

fn main() {
    read_int();
    println!("{}", if is_sorted(read_ints()) { "YES" } else { "NO" });
}
