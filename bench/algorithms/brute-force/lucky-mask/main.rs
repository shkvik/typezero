use shared::read_pair;

fn mask_of(value: i64) -> String {
    value.to_string().chars().filter(|digit| matches!(digit, '4' | '7')).collect()
}

fn main() {
    let (start, mask) = read_pair();
    let wanted = mask.to_string();
    println!("{}", (start + 1..).find(|number| mask_of(*number) == wanted).unwrap());
}
