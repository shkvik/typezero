use shared::read_pair;

fn main() {
    let (exams, sum) = read_pair();
    println!("{}", (3 * exams - sum).max(0));
}
