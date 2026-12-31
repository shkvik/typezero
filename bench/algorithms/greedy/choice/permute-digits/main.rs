use shared::read_text;

fn main() {
    let mut left = read_text().into_bytes();
    let second = read_text().into_bytes();
    left.sort();

    if left.len() < second.len() {
        left.reverse();
        println!("{}", String::from_utf8(left).unwrap());

        return;
    }

    let mut answer: Vec<u8> = Vec::new();

    while !left.is_empty() {
        let is_fitting = |index: &usize| {
            let mut least = answer.clone();
            let mut rest = left.clone();
            least.push(rest.remove(*index));
            least.extend(rest);
            least <= second
        };

        let taken = (0..left.len()).rev().find(is_fitting).unwrap();
        answer.push(left.remove(taken));
    }

    println!("{}", String::from_utf8(answer).unwrap());
}
