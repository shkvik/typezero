use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (x, y, a, b) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut outcomes = Vec::new();

    for vasya in a..=x {
        for petya in b..=y.min(vasya - 1) {
            outcomes.push((vasya, petya));
        }
    }

    println!("{}", outcomes.len());

    for (vasya, petya) in outcomes {
        println!("{vasya} {petya}");
    }
}
