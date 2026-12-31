use shared::{read_int, read_ints};

fn main() {
    read_int();
    let numbers = read_ints();
    let sum = numbers.iter().sum::<i64>() as usize;
    let mut reached = vec![false; sum + 1];
    reached[0] = true;

    for value in &numbers {
        for total in (*value as usize..=sum).rev() {
            reached[total] |= reached[total - *value as usize];
        }
    }
    if sum % 2 == 1 || !reached[sum / 2] {
        println!("0");

        return;
    }

    let lowest: Vec<u32> = numbers.iter().map(|value| value.trailing_zeros()).collect();
    let place = (0..lowest.len()).min_by_key(|index| lowest[*index]).unwrap();
    println!("1\n{}", place + 1);
}
