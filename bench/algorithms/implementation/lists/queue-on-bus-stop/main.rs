use shared::{read_ints, read_pair};

fn main() {
    let (_, seats) = read_pair();
    let mut buses = 1;
    let mut taken = 0;

    for group in read_ints() {
        if taken + group > seats {
            buses += 1;
            taken = 0;
        }

        taken += group;
    }

    println!("{buses}");
}
