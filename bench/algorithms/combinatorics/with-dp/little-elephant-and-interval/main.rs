use shared::read_pair;

fn up_to(most: i64) -> i64 {
    if most < 10 {
        return most;
    }

    let first = most / 10i64.pow(most.ilog10());
    most / 10 + 9 - (first > most % 10) as i64
}

fn main() {
    let (from, to) = read_pair();
    println!("{}", up_to(to) - up_to(from - 1));
}
