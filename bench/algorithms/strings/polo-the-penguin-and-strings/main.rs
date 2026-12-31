use shared::read_pair;

fn main() {
    let (length, distinct) = read_pair();

    if distinct > length || (distinct == 1 && length > 1) {
        println!("-1");
    } else if distinct == 1 {
        println!("a");
    } else {
        let start: String = "ab".chars().cycle().take((length - distinct + 2) as usize).collect();
        println!("{}{}", start, &"cdefghijklmnopqrstuvwxyz"[..distinct as usize - 2]);
    }
}
