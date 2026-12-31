use shared::read_pair;

type Vector = (i64, i64);

fn turned(own: Vector) -> Vector {
    (own.1, -own.0)
}

fn dot(one: Vector, other: Vector) -> i64 {
    one.0 * other.0 + one.1 * other.1
}

/// If a vector is a sum of steps that can be turned.
fn is_made_of(own: Vector, step: Vector) -> bool {
    let size = dot(step, step);

    if size == 0 {
        return own == (0, 0);
    }

    dot(own, step) % size == 0 && dot(own, turned(step)) % size == 0
}

fn main() {
    let mut from = read_pair();
    let to = read_pair();
    let step = read_pair();
    let mut is_found = false;

    for _ in 0..4 {
        is_found |= is_made_of((to.0 - from.0, to.1 - from.1), step);
        from = turned(from);
    }

    println!("{}", if is_found { "YES" } else { "NO" });
}
