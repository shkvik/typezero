use shared::{read_pair, read_text};

fn main() {
    let (_, seconds) = read_pair();
    let queue = (0..seconds).fold(read_text(), |queue, _| queue.replace("BG", "GB"));
    println!("{queue}");
}
