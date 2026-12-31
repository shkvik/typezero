use shared::read_triple;

fn main() {
    let (over, under, wanted) = read_triple();
    let mut rest = over;

    for place in 1..=under {
        if rest * 10 / under == wanted {
            println!("{place}");

            return;
        }

        rest = rest * 10 % under;
    }

    println!("-1");
}
