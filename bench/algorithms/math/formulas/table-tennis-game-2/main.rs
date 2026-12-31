use shared::read_triple;

fn main() {
    let (points, misha, vanya) = read_triple();
    let first = misha / points;
    let second = vanya / points;
    let is_broken = (first == 0 && vanya % points != 0) || (second == 0 && misha % points != 0);
    println!("{}", if is_broken { -1 } else { first + second });
}
