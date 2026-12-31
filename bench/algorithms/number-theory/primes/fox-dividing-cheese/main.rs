use shared::read_pair;

fn split(weight: i64) -> ([i64; 3], i64) {
    let mut rest = weight;
    let counts = [2, 3, 5].map(|factor| {
        let mut count = 0;

        while rest % factor == 0 {
            rest /= factor;
            count += 1;
        }

        count
    });

    (counts, rest)
}

fn main() {
    let (first, second) = read_pair();
    let (one, one_rest) = split(first);
    let (other, other_rest) = split(second);
    let steps: i64 = one.iter().zip(other).map(|(count, own)| (count - own).abs()).sum();
    println!("{}", if one_rest == other_rest { steps } else { -1 });
}
