use shared::read_triple;

fn main() {
    let (a1, b1, c1) = read_triple();
    let (a2, b2, c2) = read_triple();
    let is_all1 = a1 == 0 && b1 == 0;
    let is_all2 = a2 == 0 && b2 == 0;
    let points = if is_all1 && c1 != 0 || is_all2 && c2 != 0 {
        0
    } else if is_all1 || is_all2 {
        -1
    } else if a1 * b2 != a2 * b1 {
        1
    } else if a1 * c2 == a2 * c1 && b1 * c2 == b2 * c1 {
        -1
    } else {
        0
    };

    println!("{points}");
}
