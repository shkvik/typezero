use shared::{power, read_int, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let size = read_int();
    let factorials = Factorials::new(size, MODULO);
    let half = (size - 1) / 2;
    let mut answers = Vec::new();
    let mut later = 0;

    for vertex in (1..=size).rev() {
        let orders = factorials.of(size - vertex) * factorials.of(vertex - 1) % MODULO;
        let choices = if vertex == 1 { 1 } else { factorials.choose(half, vertex - 1) };
        let share = later * power(vertex, MODULO - 2, MODULO) % MODULO;
        let own = (orders * choices % MODULO - share + MODULO) % MODULO;
        answers.push(own.to_string());
        later = (later + own) % MODULO;
    }

    answers.reverse();
    println!("{}", answers.join(" "));
}
