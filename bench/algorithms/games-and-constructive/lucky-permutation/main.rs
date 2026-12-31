use shared::read_int;

fn main() {
    let size = read_int() as usize;

    if size % 4 > 1 {
        println!("-1");

        return;
    }

    let mut lucky = vec![0; size + 1];
    lucky[(size + 1) / 2] = (size + 1) / 2;

    for place in (1..size / 2).step_by(2) {
        lucky[place] = place + 1;
        lucky[place + 1] = size - place + 1;
        lucky[size - place + 1] = size - place;
        lucky[size - place] = place;
    }

    let texts: Vec<String> = lucky[1..].iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
