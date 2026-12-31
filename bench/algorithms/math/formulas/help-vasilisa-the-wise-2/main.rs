use shared::read_pair;
use std::collections::HashSet;

fn scheme() -> String {
    let (first_row, second_row) = read_pair();
    let (first_column, second_column) = read_pair();
    let (main, side) = read_pair();

    for gem in 1..10 {
        let gems = [gem, first_row - gem, first_column - gem, main - gem];
        let [_, right, lower, last] = gems;
        let fits = gems.iter().all(|own| (1..10).contains(own));
        let different = HashSet::from(gems).len() == 4;
        if fits
            && different
            && lower + last == second_row
            && right + last == second_column
            && right + lower == side
        {
            return format!("{gem} {right}\n{lower} {last}");
        }
    }

    String::from("-1")
}

fn main() {
    println!("{}", scheme());
}
