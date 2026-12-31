use shared::read_triple;

fn main() {
    let (plates, table, plate) = read_triple();
    let is_enough = match plates {
        1 => plate <= table,
        2 => 2 * plate <= table,
        _ => {
            let angle = std::f64::consts::PI / plates as f64;
            plate <= table && (table - plate) as f64 * angle.sin() + 1e-8 >= plate as f64
        }
    };

    println!("{}", if is_enough { "YES" } else { "NO" });
}
