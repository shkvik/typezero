use shared::read_triple;

fn main() {
    let (people, ahead, behind) = read_triple();
    println!("{}", people - (ahead + 1).max(people - behind) + 1);
}
