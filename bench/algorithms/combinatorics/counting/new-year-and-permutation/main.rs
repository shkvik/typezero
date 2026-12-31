use shared::read_pair;

fn main() {
    let (size, modulo) = read_pair();
    let mut factorials = vec![1];

    for factor in 1..=size {
        factorials.push(factorials[factor as usize - 1] * factor % modulo);
    }

    let mut answer = 0;

    for length in 1..=size {
        let places = size - length + 1;
        let inner = factorials[length as usize] * places % modulo;
        answer = (answer + inner * factorials[places as usize]) % modulo;
    }

    println!("{answer}");
}
