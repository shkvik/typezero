use shared::{read_int, read_text};

fn main() {
    read_int();
    let letters = read_text().into_bytes();
    let steps = letters.windows(4).map(|part| -> i64 {
        let one = |(own, wanted): (&u8, &u8)| {
            let distance = (*own as i64 - *wanted as i64).abs();
            distance.min(26 - distance)
        };

        part.iter().zip(b"ACTG").map(one).sum()
    });

    println!("{}", steps.min().unwrap());
}
