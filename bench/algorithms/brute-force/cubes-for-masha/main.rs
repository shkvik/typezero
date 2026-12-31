use shared::{read_int, read_ints};

fn can_show(cubes: &[Vec<i64>], digits: &[i64], used: u32) -> bool {
    let Some((digit, rest)) = digits.split_first() else {
        return true;
    };

    cubes.iter().enumerate().any(|(index, cube)| {
        used >> index & 1 == 0 && cube.contains(digit) && can_show(cubes, rest, used | 1 << index)
    })
}

fn main() {
    let cubes: Vec<Vec<i64>> = (0..read_int()).map(|_| read_ints()).collect();
    let digits_of =
        |value: i64| value.to_string().bytes().map(|digit| (digit - b'0') as i64).collect::<Vec<i64>>();
    let mut value = 1;

    while can_show(&cubes, &digits_of(value), 0) {
        value += 1;
    }

    println!("{}", value - 1);
}
