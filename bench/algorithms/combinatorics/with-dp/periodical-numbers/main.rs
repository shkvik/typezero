use shared::read_pair;

fn length_of(value: i64) -> usize {
    (i64::BITS - value.leading_zeros()) as usize
}

/// The numbers of a length that are not above the limit and repeat a shorter part.
fn of_length(length: usize, limit: i64) -> i64 {
    let mut exact = vec![0; length];

    for size in (1..length).filter(|size| length % size == 0) {
        let mut count = 1 << (size - 1);

        if length == length_of(limit) {
            let start = limit >> (length - size);
            let whole = (0..length / size).fold(0, |whole, _| whole << size | start);
            count = start - count + (whole <= limit) as i64;
        }

        let shorter: i64 = (1..size).filter(|part| size % part == 0).map(|part| exact[part]).sum();
        exact[size] = count - shorter;
    }

    exact.iter().sum()
}

fn up_to(limit: i64) -> i64 {
    (1..=length_of(limit)).map(|length| of_length(length, limit)).sum()
}

fn main() {
    let (low, high) = read_pair();
    println!("{}", up_to(high) - up_to(low - 1));
}
