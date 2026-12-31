use shared::{read_int, read_text};

fn main() {
    read_int();
    let line = read_text();
    let text = line.trim().as_bytes();
    let length = text.len();
    // The fewest moves for each part of the text.
    let mut best = vec![vec![0; length + 1]; length + 1];

    for from in (0..length).rev() {
        for to in from + 1..=length {
            let same = (from + 1..to).filter(|middle| text[*middle] == text[from]);
            let fewest = same.map(|middle| best[from + 1][middle] + best[middle][to]).min();
            best[from][to] = (1 + best[from + 1][to]).min(fewest.unwrap_or(length));
        }
    }

    println!("{}", best[0][length]);
}
