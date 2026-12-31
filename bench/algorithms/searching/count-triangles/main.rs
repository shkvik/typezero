use shared::read_ints;

fn main() {
    let sides = read_ints();
    let (a, b, c, d) = (sides[0], sides[1], sides[2], sides[3]);
    let mut changes = vec![0; (b + c + 2) as usize];

    for first in a..=b {
        changes[(first + b) as usize] += 1;
        changes[(first + c + 1) as usize] -= 1;
    }

    let mut ways = 0;
    let mut triangles = 0;

    for (change, sum) in changes.iter().zip(0..) {
        ways += change;
        triangles += ways * (d.min(sum - 1) - c + 1).max(0);
    }

    println!("{triangles}");
}
