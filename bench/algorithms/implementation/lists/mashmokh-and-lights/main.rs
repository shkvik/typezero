use shared::{read_ints, read_pair};

fn main() {
    let (lights, _) = read_pair();
    let buttons = read_ints();
    let turned: Vec<String> = (1..=lights)
        .map(|light| buttons.iter().find(|button| **button <= light).unwrap().to_string())
        .collect();
    println!("{}", turned.join(" "));
}
