use shared::{read_pair, read_text};

fn main() {
    let (rows, columns) = read_pair();
    let cake: Vec<Vec<u8>> = (0..rows).map(|_| read_text().into_bytes()).collect();
    let mut cells = 0;

    for line in &cake {
        for column in 0..columns as usize {
            if !line.contains(&b'S') || cake.iter().all(|other| other[column] != b'S') {
                cells += 1;
            }
        }
    }

    println!("{cells}");
}
