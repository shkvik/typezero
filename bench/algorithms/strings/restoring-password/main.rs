use shared::read_text;

fn main() {
    let code = read_text().into_bytes();
    let digits: Vec<String> = (0..10).map(|_| read_text()).collect();
    let password: String = code
        .chunks(10)
        .map(|part| digits.iter().position(|digit| digit.as_bytes() == part).unwrap().to_string())
        .collect();
    println!("{password}");
}
