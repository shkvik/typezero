use shared::{at, read_ints, read_pair};

fn main() {
    let (cities, home) = read_pair();
    let criminals = read_ints();
    let mut caught = criminals[home as usize - 1];

    for distance in 1..cities {
        let left = home - 1 - distance;
        let right = home - 1 + distance;
        let count = at(&criminals, left) + at(&criminals, right);
        let is_paired = left >= 0 && right < cities;

        if !is_paired || count == 2 {
            caught += count;
        }
    }

    println!("{caught}");
}
