use shared::read_pair;

fn main() {
    let (rows, people) = read_pair();

    for seat in 1..=2 * rows {
        if seat + 2 * rows <= people {
            print!("{} ", seat + 2 * rows);
        }
        if seat <= people {
            print!("{seat} ");
        }
    }

    println!();
}
