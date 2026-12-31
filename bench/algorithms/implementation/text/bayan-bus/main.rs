use shared::read_int;

fn main() {
    let people = read_int();
    let mut rows = vec![vec!["."; 0]; 4];
    let mut taken = 0;

    for column in 0..11 {
        for row in 0..4 {
            if row == 2 && column > 0 {
                continue;
            }

            rows[row].push(if taken < people { "O" } else { "#" });
            taken += 1;
        }
    }

    println!("+------------------------+");
    println!("|{}.|D|)", rows[0].join("."));
    println!("|{}.|.|", rows[1].join("."));
    println!("|{}.......................|", rows[2].join("."));
    println!("|{}.|.|)", rows[3].join("."));
    println!("+------------------------+");
}
