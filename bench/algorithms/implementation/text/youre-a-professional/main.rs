use shared::{read_text, read_triple};

fn main() {
    let (friends, items, threshold) = read_triple();
    let mut likes = vec![0; items as usize];

    for _ in 0..friends {
        for (index, letter) in read_text().chars().enumerate() {
            likes[index] += (letter == 'Y') as i64;
        }
    }

    println!("{}", likes.iter().filter(|count| **count >= threshold).count());
}
