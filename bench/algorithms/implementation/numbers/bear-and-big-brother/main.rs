use shared::read_pair;

fn main() {
    let (mut limak, mut bob) = read_pair();
    let mut years = 0;

    while limak <= bob {
        limak *= 3;
        bob *= 2;
        years += 1;
    }

    println!("{years}");
}
