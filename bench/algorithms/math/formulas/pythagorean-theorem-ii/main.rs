use shared::read_int;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let longest = read_int();
    let mut triangles = 0;
    let mut m = 2;

    while m * m < longest {
        for k in (m % 2 + 1..m).step_by(2) {
            let side = m * m + k * k;

            if side > longest {
                break;
            }
            if common(m, k) == 1 {
                triangles += longest / side;
            }
        }

        m += 1;
    }

    println!("{triangles}");
}
