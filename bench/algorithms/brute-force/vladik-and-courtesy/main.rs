use shared::read_pair;

fn main() {
    let (mut own, mut other) = read_pair();
    let mut count = 1;

    while own >= count {
        own -= count;
        (own, other) = (other, own);
        count += 1;
    }

    println!("{}", if count % 2 == 1 { "Vladik" } else { "Valera" });
}
