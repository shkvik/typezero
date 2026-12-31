use shared::{read_int, read_ints};

fn main() {
    for _ in 0..read_int() {
        read_int();
        let mut counts = [0; 101];

        for report in read_ints() {
            counts[report as usize] += 1;
        }

        println!("{}", if counts.windows(2).all(|pair| pair[1] <= pair[0]) { "YES" } else { "NO" });
    }
}
